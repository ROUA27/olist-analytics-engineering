"""Kit de corruption : vos tests détectent-ils une incohérence ?

Pour chaque scénario, le script :
  1. recharge les données brutes propres (scripts/load_raw.sql) ;
  2. applique le scénario, un fichier .sql qui abîme le schéma raw ;
  3. lance dbt build (sans les snapshots, pour ne pas polluer l'historique) ;
  4. regarde si au moins un test ou un modèle tombe en erreur.

Un test en `warn` ne compte pas comme une détection : seul un échec bloquant
arrête une mise en production.

À la fin, le script recharge les données propres et relance dbt build.

Usage, depuis la racine du projet, environnement virtuel activé :
    python scripts/verifier_detection.py
    python scripts/verifier_detection.py --data data_sample        # plus rapide
    python scripts/verifier_detection.py --only p3                 # un seul scénario
    python scripts/verifier_detection.py --scenarios scripts/corruption autre/dossier
"""
import argparse
import json
import pathlib
import shutil
import subprocess
import sys
import time

import duckdb

BASE = "olist.duckdb"
RUN_RESULTS = pathlib.Path("target/run_results.json")


def charger_brut(dossier_data: str) -> None:
    sql = pathlib.Path("scripts/load_raw.sql").read_text(encoding="utf-8")
    if dossier_data.rstrip("/") != "data":
        sql = sql.replace("'data/", f"'{dossier_data.rstrip('/')}/")
    con = duckdb.connect(BASE)
    con.execute(sql)
    con.close()


def appliquer(scenario: pathlib.Path) -> None:
    con = duckdb.connect(BASE)
    con.execute(scenario.read_text(encoding="utf-8"))
    con.close()


def description(scenario: pathlib.Path) -> str:
    """Première ligne de commentaire du fichier, sans le « -- »."""
    for ligne in scenario.read_text(encoding="utf-8").splitlines():
        if ligne.startswith("--"):
            return ligne.lstrip("- ").strip()
    return scenario.stem


def dbt_build(dbt: str) -> tuple[bool, list[str], str]:
    """Renvoie (au moins une erreur ?, noeuds en erreur, fin de la sortie)."""
    if RUN_RESULTS.exists():
        RUN_RESULTS.unlink()
    proc = subprocess.run(
        [dbt, "build", "--exclude", "resource_type:snapshot"],
        capture_output=True, text=True,
    )
    sortie = (proc.stdout + proc.stderr).strip().splitlines()
    if not RUN_RESULTS.exists():
        # dbt n'a même pas pu démarrer (erreur de compilation, YAML invalide...)
        return True, ["dbt n'a pas pu s'exécuter"], "\n".join(sortie[-15:])
    resultats = json.loads(RUN_RESULTS.read_text(encoding="utf-8"))["results"]
    # unique_id : "test.olist.unique_stg_olist__orders_order_id.4f3e2a",
    # "model.olist.fct_orders" ou "unit_test.olist.int_orders_enriched.cas"
    en_erreur = [
        r["unique_id"].split(".")[2] if not r["unique_id"].startswith("unit_test.")
        else ".".join(r["unique_id"].split(".")[2:])
        for r in resultats
        if r["status"] in ("fail", "error")
    ]
    return bool(en_erreur), en_erreur, "\n".join(sortie[-15:])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--data", default="data",
                        help="dossier des CSV bruts (défaut : data)")
    parser.add_argument("--scenarios", nargs="+", default=["scripts/corruption"],
                        help="dossier(s) contenant les scénarios .sql")
    parser.add_argument("--only", default="",
                        help="préfixes de scénarios à lancer, séparés par des virgules")
    args = parser.parse_args()

    if not pathlib.Path("dbt_project.yml").exists():
        sys.exit("Lancez ce script depuis la racine du projet dbt.")
    dbt = shutil.which("dbt")
    if dbt is None:
        sys.exit("Commande dbt introuvable : activez l'environnement virtuel.")

    scenarios = sorted((p for d in args.scenarios for p in pathlib.Path(d).glob("*.sql")),
                       key=lambda p: p.stem)
    if args.only:
        prefixes = [p.strip() for p in args.only.split(",") if p.strip()]
        scenarios = [s for s in scenarios if any(s.stem.startswith(p) for p in prefixes)]
    if not scenarios:
        sys.exit("Aucun scénario trouvé.")

    debut = time.time()
    print("Données propres : chargement et dbt build...", flush=True)
    charger_brut(args.data)
    erreur, noeuds, fin = dbt_build(dbt)
    if erreur:
        print("\nLe projet échoue déjà sur les données propres :")
        print("  " + ", ".join(noeuds[:10]))
        print(fin)
        print("\nCorrigez d'abord le projet : sans base verte, une détection ne prouve rien.")
        return 2

    lignes = []
    for scenario in scenarios:
        print(f"{scenario.stem} : {description(scenario)}", flush=True)
        charger_brut(args.data)
        appliquer(scenario)
        erreur, noeuds, _ = dbt_build(dbt)
        lignes.append((scenario.stem, description(scenario), erreur, noeuds))

    print("Remise en état : données propres et dbt build...", flush=True)
    charger_brut(args.data)
    dbt_build(dbt)

    print("\n| Scénario | Ce qui est cassé | Résultat | Ce qui a échoué |")
    print("|---|---|---|---|")
    for nom, desc, erreur, noeuds in lignes:
        resultat = "DÉTECTÉ" if erreur else "non détecté"
        noms = [n if len(n) <= 50 else n[:49] + "…" for n in noeuds[:3]]
        detail = ", ".join(noms) + (f" (+{len(noeuds) - 3})" if len(noeuds) > 3 else "")
        print(f"| {nom} | {desc} | {resultat} | {detail} |")
    detectes = sum(1 for _, _, e, _ in lignes if e)
    print(f"\n{detectes} / {len(lignes)} scénarios détectés "
          f"({time.time() - debut:.0f} s).")
    return 0 if detectes == len(lignes) else 1


if __name__ == "__main__":
    sys.exit(main())
