# Tifosi – Base de données MySQL

Base de données du restaurant de street-food italien **Tifosi** : focaccias, ingrédients, boissons, marques, menus et clients.

## Contenu

| Fichier | Rôle |
|---|---|
| `01_creation_schema.sql` | Création de la base `tifosi`, de l'utilisateur `tifosi` et des tables avec leurs contraintes |
| `02_insertion_donnees.sql` | Insertion des données de test (marques, ingrédients, focaccias, boissons, compositions) |
| `03_requetes_test.sql` | Les 10 requêtes de vérification avec résultats attendus et obtenus |

## Exécution

Les scripts s'exécutent dans l'ordre :

```bash
mysql -u root -p < 01_creation_schema.sql
mysql -u tifosi -p tifosi < 02_insertion_donnees.sql
mysql -u tifosi -p tifosi -t < 03_requetes_test.sql
```

Compatible MySQL 8.0.16+ et MariaDB 10.4+.
