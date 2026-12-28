-- =============================================================================
--  Projet  : Tifosi - Restaurant de street-food italien
--  Fichier : 03_requetes_test.sql
--  Objet   : Requêtes de vérification de la base tifosi.
--  Prérequis : les scripts 01_creation_schema.sql et 02_insertion_donnees.sql
--              ont été exécutés.
--  Usage   : mysql -u tifosi -p tifosi -t < 03_requetes_test.sql
--
--  Pour chaque requête sont indiqués : le numéro et le but, le code SQL, le
--  résultat attendu (établi à partir des fichiers Excel fournis), le résultat
--  obtenu à l'exécution, et le commentaire sur les éventuels écarts.
--  Environnements de test : MySQL 8.4.13 et MariaDB 10.4.32 (XAMPP), sur une
--  base vierge avec le jeu de données complet. Résultats identiques sur les
--  deux SGBD.
-- =============================================================================

SET NAMES utf8mb4;
USE tifosi;


-- =============================================================================
-- Requête 1
-- But : afficher la liste des noms des focaccias par ordre alphabétique
--       croissant.
-- =============================================================================
SELECT nom
FROM focaccia
ORDER BY nom ASC;

-- Résultat attendu : 8 lignes
--   Américaine, Emmentalaccia, Gorgonzollaccia, Hawaienne, Mozaccia,
--   Paysanne, Raclaccia, Tradizione
--
-- Résultat obtenu : 8 lignes
--   +-----------------+
--   | nom             |
--   +-----------------+
--   | Américaine      |
--   | Emmentalaccia   |
--   | Gorgonzollaccia |
--   | Hawaienne       |
--   | Mozaccia        |
--   | Paysanne        |
--   | Raclaccia       |
--   | Tradizione      |
--   +-----------------+
--
-- Écart : aucun. Grâce à la collation utf8mb4_unicode_ci, « Américaine » est
-- bien classée à la lettre A malgré son accent.


-- =============================================================================
-- Requête 2
-- But : afficher le nombre total d'ingrédients.
-- =============================================================================
SELECT COUNT(*) AS nombre_ingredients
FROM ingredient;

-- Résultat attendu : 25 (nombre de lignes du fichier ingredient.xlsx)
--
-- Résultat obtenu :
--   +--------------------+
--   | nombre_ingredients |
--   +--------------------+
--   |                 25 |
--   +--------------------+
--
-- Écart : aucun. Le total compte tous les ingrédients référencés, y compris
-- ceux qui ne sont utilisés dans aucune recette (voir requête 9).


-- =============================================================================
-- Requête 3
-- But : afficher le prix moyen des focaccias.
-- =============================================================================
SELECT ROUND(AVG(prix), 2) AS prix_moyen
FROM focaccia;

-- Résultat attendu : 10.38
--   (9.80 + 10.80 + 8.90 + 9.80 + 8.90 + 11.20 + 10.80 + 12.80) / 8
--   = 83.00 / 8 = 10.375, arrondi au centime : 10.38
--
-- Résultat obtenu :
--   +------------+
--   | prix_moyen |
--   +------------+
--   |      10.38 |
--   +------------+
--
-- Écart : aucun. Sans ROUND(), AVG() renvoie 10.375000 : l'arrondi à deux
-- décimales a été ajouté pour obtenir un prix exprimé en euros et centimes.


-- =============================================================================
-- Requête 4
-- But : afficher la liste des boissons avec leur marque, triée par nom de
--       boisson.
-- =============================================================================
-- Jointure interne : chaque boisson a obligatoirement une marque
-- (id_marque NOT NULL), aucune boisson ne peut donc être perdue.
SELECT b.nom AS boisson,
       m.nom AS marque
FROM boisson AS b
INNER JOIN marque AS m ON m.id_marque = b.id_marque
ORDER BY b.nom ASC;

-- Résultat attendu : 12 lignes, les 12 boissons de boisson.xlsx triées par nom
--
-- Résultat obtenu : 12 lignes
--   +---------------------------+-------------+
--   | boisson                   | marque      |
--   +---------------------------+-------------+
--   | Capri-sun                 | Coca-cola   |
--   | Coca-cola original        | Coca-cola   |
--   | Coca-cola zéro            | Coca-cola   |
--   | Eau de source             | Cristalline |
--   | Fanta citron              | Coca-cola   |
--   | Fanta orange              | Coca-cola   |
--   | Lipton Peach              | Pepsico     |
--   | Lipton zéro citron        | Pepsico     |
--   | Monster energy ultra blue | Monster     |
--   | Monster energy ultra gold | Monster     |
--   | Pepsi                     | Pepsico     |
--   | Pepsi Max Zéro            | Pepsico     |
--   +---------------------------+-------------+
--
-- Écart : aucun. Le tri ignore la casse et les accents (« Lipton Peach »
-- précède « Lipton zéro citron »), conformément à l'ordre alphabétique usuel.


-- =============================================================================
-- Requête 5
-- But : afficher la liste des ingrédients pour une Raclaccia.
-- =============================================================================
-- La quantité est affichée en complément : elle est utile en cuisine et
-- permet de vérifier les quantités saisies.
SELECT i.nom      AS ingredient,
       c.quantite AS quantite_g
FROM focaccia AS f
INNER JOIN comprend   AS c ON c.id_focaccia   = f.id_focaccia
INNER JOIN ingredient AS i ON i.id_ingredient = c.id_ingredient
WHERE f.nom = 'Raclaccia'
ORDER BY i.nom ASC;

-- Résultat attendu : 7 lignes
--   Base tomate, raclette, cresson, ail, champignon, parmesan, poivre
--   (recette de focaccia.xlsx)
--
-- Résultat obtenu : 7 lignes
--   +-------------+------------+
--   | ingredient  | quantite_g |
--   +-------------+------------+
--   | Ail         |          2 |
--   | Base Tomate |        200 |
--   | Champignon  |         40 |
--   | Cresson     |         20 |
--   | Parmesan    |         50 |
--   | Poivre      |          1 |
--   | Raclette    |         50 |
--   +-------------+------------+
--
-- Écart : aucun. Les 7 ingrédients sont présents ; seul l'ordre diffère du
-- fichier source car le résultat est trié par ordre alphabétique.


-- =============================================================================
-- Requête 6
-- But : afficher le nom et le nombre d'ingrédients pour chaque focaccia.
-- =============================================================================
-- LEFT JOIN : une focaccia sans aucun ingrédient serait tout de même listée
-- (avec 0), au lieu de disparaître du résultat comme avec un INNER JOIN.
SELECT f.nom                   AS focaccia,
       COUNT(c.id_ingredient)  AS nombre_ingredients
FROM focaccia AS f
LEFT JOIN comprend AS c ON c.id_focaccia = f.id_focaccia
GROUP BY f.id_focaccia, f.nom
ORDER BY f.nom ASC;

-- Résultat attendu : 8 lignes (décompte des recettes de focaccia.xlsx)
--   Américaine 8, Emmentalaccia 7, Gorgonzollaccia 8, Hawaienne 9,
--   Mozaccia 10, Paysanne 12, Raclaccia 7, Tradizione 9
--
-- Résultat obtenu : 8 lignes
--   +-----------------+--------------------+
--   | focaccia        | nombre_ingredients |
--   +-----------------+--------------------+
--   | Américaine      |                  8 |
--   | Emmentalaccia   |                  7 |
--   | Gorgonzollaccia |                  8 |
--   | Hawaienne       |                  9 |
--   | Mozaccia        |                 10 |
--   | Paysanne        |                 12 |
--   | Raclaccia       |                  7 |
--   | Tradizione      |                  9 |
--   +-----------------+--------------------+
--
-- Écart : aucun. Le total (70) correspond au nombre de lignes de la table
-- comprend.


-- =============================================================================
-- Requête 7
-- But : afficher le nom de la focaccia qui a le plus d'ingrédients.
-- =============================================================================
-- La sous-requête calcule le nombre maximal d'ingrédients ; HAVING conserve
-- toutes les focaccias qui atteignent ce maximum. Cette écriture est préférée
-- à ORDER BY ... LIMIT 1, qui n'afficherait qu'une seule focaccia en cas
-- d'égalité.
SELECT f.nom                  AS focaccia,
       COUNT(c.id_ingredient) AS nombre_ingredients
FROM focaccia AS f
INNER JOIN comprend AS c ON c.id_focaccia = f.id_focaccia
GROUP BY f.id_focaccia, f.nom
HAVING COUNT(c.id_ingredient) = (
    SELECT MAX(t.nb)
    FROM (
        SELECT COUNT(*) AS nb
        FROM comprend
        GROUP BY id_focaccia
    ) AS t
);

-- Résultat attendu : 1 ligne, Paysanne (12 ingrédients)
--
-- Résultat obtenu : 1 ligne
--   +----------+--------------------+
--   | focaccia | nombre_ingredients |
--   +----------+--------------------+
--   | Paysanne |                 12 |
--   +----------+--------------------+
--
-- Écart : aucun. Le nombre d'ingrédients est affiché en plus du nom pour
-- justifier le résultat.


-- =============================================================================
-- Requête 8
-- But : afficher la liste des focaccias qui contiennent de l'ail.
-- =============================================================================
SELECT f.nom AS focaccia
FROM focaccia AS f
INNER JOIN comprend   AS c ON c.id_focaccia   = f.id_focaccia
INNER JOIN ingredient AS i ON i.id_ingredient = c.id_ingredient
WHERE i.nom = 'Ail'
ORDER BY f.nom ASC;

-- Résultat attendu : 4 lignes
--   Gorgonzollaccia, Mozaccia, Paysanne, Raclaccia
--
-- Résultat obtenu : 4 lignes
--   +-----------------+
--   | focaccia        |
--   +-----------------+
--   | Gorgonzollaccia |
--   | Mozaccia        |
--   | Paysanne        |
--   | Raclaccia       |
--   +-----------------+
--
-- Écart : aucun. La clé primaire de comprend empêche qu'un ingrédient figure
-- deux fois dans une recette : aucun doublon n'est donc possible (DISTINCT
-- inutile).


-- =============================================================================
-- Requête 9
-- But : afficher la liste des ingrédients inutilisés.
-- =============================================================================
-- LEFT JOIN puis IS NULL : on garde les ingrédients qui n'ont aucune
-- correspondance dans la table comprend.
SELECT i.nom AS ingredient
FROM ingredient AS i
LEFT JOIN comprend AS c ON c.id_ingredient = i.id_ingredient
WHERE c.id_ingredient IS NULL
ORDER BY i.nom ASC;

-- Résultat attendu : 2 lignes
--   Salami, Tomate cerise (présents dans ingredient.xlsx mais dans aucune
--   recette de focaccia.xlsx)
--
-- Résultat obtenu : 2 lignes
--   +---------------+
--   | ingredient    |
--   +---------------+
--   | Salami        |
--   | Tomate cerise |
--   +---------------+
--
-- Écart : aucun.


-- =============================================================================
-- Requête 10
-- But : afficher la liste des focaccias qui n'ont pas de champignons.
-- =============================================================================
-- NOT EXISTS : on conserve les focaccias pour lesquelles il n'existe aucune
-- ligne de composition avec l'ingrédient « Champignon ». Contrairement à
-- NOT IN, cette écriture reste correcte même en présence de valeurs NULL.
SELECT f.nom AS focaccia
FROM focaccia AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM comprend AS c
    INNER JOIN ingredient AS i ON i.id_ingredient = c.id_ingredient
    WHERE c.id_focaccia = f.id_focaccia
      AND i.nom = 'Champignon'
)
ORDER BY f.nom ASC;

-- Résultat attendu : 2 lignes
--   Américaine, Hawaienne
--
-- Résultat obtenu : 2 lignes
--   +------------+
--   | focaccia   |
--   +------------+
--   | Américaine |
--   | Hawaienne  |
--   +------------+
--
-- Écart : aucun.


-- =============================================================================
-- Bilan
-- Les 10 requêtes renvoient les résultats attendus : aucun écart constaté
-- entre les données des fichiers Excel et le contenu de la base.
-- =============================================================================
