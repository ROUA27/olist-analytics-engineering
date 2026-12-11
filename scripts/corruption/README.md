# Kit de corruption

Chaque fichier `.sql` de ce dossier abîme les données brutes (schéma `raw`) d'une
manière réaliste. Le script `scripts/verifier_detection.py` les applique un par un,
lance `dbt build` et dit si vos tests ont repéré le problème.

```bash
python scripts/verifier_detection.py                    # jeu complet
python scripts/verifier_detection.py --data data_sample # plus rapide
python scripts/verifier_detection.py --only p3          # un seul scénario
```

| Scénario | Ce qui est cassé |
|---|---|
| `p1` | 1 % des commandes chargées deux fois |
| `p2` | 1 % des paiements pointent vers une commande inconnue |
| `p3` | 2 % des commandes livrées ont une livraison antérieure à l'achat |

Règles du jeu :

- le projet doit d'abord passer sur les données propres (sinon le script s'arrête) ;
- un test en `warn` ne compte pas : seule une erreur bloque une mise en production ;
- le script remet les données propres à la fin, mais ne touche pas aux snapshots.

Pour la correction, d'autres scénarios, non publiés, seront lancés de la même façon.
Écrire un test « sur mesure » pour p1, p2 ou p3 ne suffit donc pas : protégez
votre indicateur contre ce qui peut réellement le fausser.
