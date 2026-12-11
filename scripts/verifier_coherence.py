"""Un indicateur produit-il la même valeur partout où on le consomme ?

Chaque fichier indicateurs/<nom>.yml décrit trois points de consommation :
  sql       une requête directe sur le mart (ce que ferait un analyste) ;
  metrique  la métrique de la couche sémantique, lue avec `mf query` ;
  csv       l'export lu par le tableau de bord.

Le script lit les trois, ligne par ligne (par mois, par catégorie...),
et signale tout écart. Les fichiers dont le nom commence par « _ » sont ignorés.

Convention : dans la requête SQL et dans le CSV, la dernière colonne est la
valeur ; les colonnes précédentes sont les axes, dans le même ordre que
group_by. Les dates sont comparées au jour près (« 2017-03-01 »).

Usage, depuis la racine du projet, après `dbt build` :
    python scripts/verifier_coherence.py
    python scripts/verifier_coherence.py --indicateur ca_livre
"""
import argparse
import csv
import math
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

import duckdb
import yaml

BASE = "olist.duckdb"
DATE = re.compile(r"^\d{4}-\d{2}-\d{2}")


def cle(valeur) -> str:
    texte = "" if valeur is None else str(valeur).strip()
    return texte[:10] if DATE.match(texte) else texte


def nombre(valeur):
    if valeur is None or str(valeur).strip() in ("", "None", "nan", "NaN"):
        return None
    return float(valeur)


def en_dictionnaire(lignes) -> dict:
    return {tuple(cle(v) for v in ligne[:-1]): nombre(ligne[-1]) for ligne in lignes}


def lire_sql(requete: str) -> dict:
    con = duckdb.connect(BASE, read_only=True)
    try:
        return en_dictionnaire(con.execute(requete).fetchall())
    finally:
        con.close()


def lire_csv(fichier: str) -> dict:
    with open(fichier, newline="", encoding="utf-8") as f:
        lignes = list(csv.reader(f))
    return en_dictionnaire(lignes[1:])


def lire_metrique(mf: str, nom: str, group_by: str) -> dict:
    with tempfile.TemporaryDirectory() as dossier:
        sortie = pathlib.Path(dossier) / "metrique.csv"
        proc = subprocess.run(
            [mf, "query", "--metrics", nom, "--group-by", group_by, "--csv", str(sortie)],
            capture_output=True, text=True,
        )
        if proc.returncode != 0 or not sortie.exists():
            fin = (proc.stdout + proc.stderr).strip().splitlines()[-12:]
            raise RuntimeError("mf query a échoué :\n    " + "\n    ".join(fin))
        return lire_csv(str(sortie))


def egal(a, b) -> bool:
    if a is None or b is None:
        return a is None and b is None
    return math.isclose(a, b, rel_tol=1e-6, abs_tol=1e-6)


def verifier(fichier: pathlib.Path, mf: str) -> bool:
    conf = yaml.safe_load(fichier.read_text(encoding="utf-8"))
    nom = conf.get("nom", fichier.stem)
    points = conf["points"]
    print(f"\n== {nom} ==")

    lectures = {}
    try:
        lectures["sql"] = lire_sql(points["sql"])
        lectures["métrique"] = lire_metrique(
            mf, points["metrique"]["nom"], points["metrique"]["group_by"])
        lectures["csv"] = lire_csv(points["csv"]["fichier"])
    except Exception as exc:  # un point illisible = indicateur non vérifiable
        print(f"  ÉCHEC de lecture : {exc}")
        return False

    for point, valeurs in lectures.items():
        print(f"  {point:<9} {len(valeurs):>5} lignes")

    cles = sorted(set().union(*lectures.values()))
    ecarts = []
    for c in cles:
        vals = [lectures[p].get(c) for p in lectures]
        if not all(egal(vals[0], v) for v in vals[1:]):
            ecarts.append((c, vals))

    if not cles:
        print("  ÉCHEC : aucune ligne à comparer.")
        return False
    if ecarts:
        print(f"  INCOHÉRENT : {len(ecarts)} ligne(s) sur {len(cles)} diffèrent.")
        print(f"  {'axe':<24}" + "".join(f"{p:>18}" for p in lectures))
        for c, vals in ecarts[:8]:
            cellules = "".join(f"{'absent' if v is None else f'{v:,.4f}':>18}" for v in vals)
            print(f"  {' · '.join(c):<24}{cellules}")
        return False
    print(f"  COHÉRENT : {len(cles)} lignes identiques aux trois points.")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--indicateur", help="ne vérifier que cet indicateur")
    args = parser.parse_args()

    if not pathlib.Path("dbt_project.yml").exists():
        sys.exit("Lancez ce script depuis la racine du projet dbt.")
    dbt, mf = shutil.which("dbt"), shutil.which("mf")
    if dbt is None or mf is None:
        sys.exit("dbt ou mf introuvable : activez l'environnement virtuel "
                 "(pip install -r requirements.txt).")

    fichiers = sorted(p for p in pathlib.Path("indicateurs").glob("*.yml")
                      if not p.name.startswith("_"))
    if args.indicateur:
        fichiers = [p for p in fichiers if p.stem == args.indicateur]
    if not fichiers:
        sys.exit("Aucun indicateur à vérifier dans indicateurs/.")

    # mf lit target/semantic_manifest.json : on le régénère à partir du code actuel
    subprocess.run([dbt, "parse", "--quiet"], check=True)

    resultats = [verifier(f, mf) for f in fichiers]
    print(f"\n{sum(resultats)} / {len(resultats)} indicateur(s) cohérent(s).")
    return 0 if all(resultats) else 1


if __name__ == "__main__":
    sys.exit(main())
