-- =============================================================================
--  Projet  : Tifosi - Restaurant de street-food italien
--  Fichier : 02_insertion_donnees.sql
--  Objet   : Peuplement de la base tifosi avec les données de test fournies
--            (marque.xlsx, ingredient.xlsx, focaccia.xlsx, boisson.xlsx).
--  Prérequis : le script 01_creation_schema.sql a été exécuté.
--  Usage   : mysql -u tifosi -p tifosi < 02_insertion_donnees.sql
-- =============================================================================

SET NAMES utf8mb4;
USE tifosi;

-- Toutes les insertions sont faites dans une seule transaction : si une ligne
-- est refusée (contrainte violée), rien n'est enregistré et la base reste
-- dans un état cohérent.
START TRANSACTION;

-- Les identifiants sont repris tels quels des fichiers Excel afin que les
-- correspondances (boisson -> marque, focaccia -> ingrédient) restent lisibles
-- et vérifiables. Les tables sont alimentées dans l'ordre des dépendances.


-- -----------------------------------------------------------------------------
-- 1. Marques (source : marque.xlsx)
-- -----------------------------------------------------------------------------
INSERT INTO marque (id_marque, nom) VALUES
    (1, 'Coca-cola'),
    (2, 'Cristalline'),
    (3, 'Monster'),
    (4, 'Pepsico');


-- -----------------------------------------------------------------------------
-- 2. Ingrédients (source : ingredient.xlsx)
-- -----------------------------------------------------------------------------
INSERT INTO ingredient (id_ingredient, nom) VALUES
    ( 1, 'Ail'),
    ( 2, 'Ananas'),
    ( 3, 'Artichaut'),
    ( 4, 'Bacon'),
    ( 5, 'Base Tomate'),
    ( 6, 'Base crème'),
    ( 7, 'Champignon'),
    ( 8, 'Chevre'),
    ( 9, 'Cresson'),
    (10, 'Emmental'),
    (11, 'Gorgonzola'),
    (12, 'Jambon cuit'),
    (13, 'Jambon fumé'),
    (14, 'Oeuf'),
    (15, 'Oignon'),
    (16, 'Olive noire'),
    (17, 'Olive verte'),
    (18, 'Parmesan'),
    (19, 'Piment'),
    (20, 'Poivre'),
    (21, 'Pomme de terre'),
    (22, 'Raclette'),
    (23, 'Salami'),
    (24, 'Tomate cerise'),
    (25, 'Mozarella');


-- -----------------------------------------------------------------------------
-- 3. Focaccias (source : focaccia.xlsx, colonnes id, nom et prix)
-- -----------------------------------------------------------------------------
INSERT INTO focaccia (id_focaccia, nom, prix) VALUES
    (1, 'Mozaccia',         9.80),
    (2, 'Gorgonzollaccia', 10.80),
    (3, 'Raclaccia',        8.90),
    (4, 'Emmentalaccia',    9.80),
    (5, 'Tradizione',       8.90),
    (6, 'Hawaienne',       11.20),
    (7, 'Américaine',      10.80),
    (8, 'Paysanne',        12.80);


-- -----------------------------------------------------------------------------
-- 4. Boissons (source : boisson.xlsx)
-- -----------------------------------------------------------------------------
-- Le nom « Eau de source » comportait un espace final dans le fichier
-- source : il a été supprimé pour éviter les doublons et les erreurs de
-- recherche.
INSERT INTO boisson (id_boisson, nom, id_marque) VALUES
    ( 1, 'Coca-cola zéro',            1),  -- Coca-cola
    ( 2, 'Coca-cola original',        1),  -- Coca-cola
    ( 3, 'Fanta citron',              1),  -- Coca-cola
    ( 4, 'Fanta orange',              1),  -- Coca-cola
    ( 5, 'Capri-sun',                 1),  -- Coca-cola
    ( 6, 'Pepsi',                     4),  -- Pepsico
    ( 7, 'Pepsi Max Zéro',            4),  -- Pepsico
    ( 8, 'Lipton zéro citron',        4),  -- Pepsico
    ( 9, 'Lipton Peach',              4),  -- Pepsico
    (10, 'Monster energy ultra gold', 3),  -- Monster
    (11, 'Monster energy ultra blue', 3),  -- Monster
    (12, 'Eau de source',             2);  -- Cristalline


-- -----------------------------------------------------------------------------
-- 5. Composition des focaccias (source : focaccia.xlsx, colonne ingrédients)
-- -----------------------------------------------------------------------------
-- Quantités en grammes. Le fichier source indique une quantité par défaut
-- pour chaque ingrédient (ex. Ail : 2 g, Base Tomate : 200 g) ; lorsqu'une
-- quantité est précisée entre parenthèses dans la recette, elle remplace la
-- valeur par défaut. Ces exceptions sont signalées en commentaire.
INSERT INTO comprend (id_focaccia, id_ingredient, quantite) VALUES
    -- 1. Mozaccia (10 ingrédients)
    (1,  5, 200),  -- Base Tomate
    (1, 25,  50),  -- Mozarella
    (1,  9,  20),  -- Cresson
    (1, 13,  80),  -- Jambon fumé
    (1,  1,   2),  -- Ail
    (1,  3,  20),  -- Artichaut
    (1,  7,  40),  -- Champignon
    (1, 18,  50),  -- Parmesan
    (1, 20,   1),  -- Poivre
    (1, 16,  20),  -- Olive noire

    -- 2. Gorgonzollaccia (8 ingrédients)
    (2,  5, 200),  -- Base Tomate
    (2, 11,  50),  -- Gorgonzola
    (2,  9,  20),  -- Cresson
    (2,  1,   2),  -- Ail
    (2,  7,  40),  -- Champignon
    (2, 18,  50),  -- Parmesan
    (2, 20,   1),  -- Poivre
    (2, 16,  20),  -- Olive noire

    -- 3. Raclaccia (7 ingrédients)
    (3,  5, 200),  -- Base Tomate
    (3, 22,  50),  -- Raclette
    (3,  9,  20),  -- Cresson
    (3,  1,   2),  -- Ail
    (3,  7,  40),  -- Champignon
    (3, 18,  50),  -- Parmesan
    (3, 20,   1),  -- Poivre

    -- 4. Emmentalaccia (7 ingrédients)
    (4,  6, 200),  -- Base crème
    (4, 10,  50),  -- Emmental
    (4,  9,  20),  -- Cresson
    (4,  7,  40),  -- Champignon
    (4, 18,  50),  -- Parmesan
    (4, 20,   1),  -- Poivre
    (4, 15,  20),  -- Oignon

    -- 5. Tradizione (9 ingrédients)
    (5,  5, 200),  -- Base Tomate
    (5, 25,  50),  -- Mozarella
    (5,  9,  20),  -- Cresson
    (5, 12,  80),  -- Jambon cuit
    (5,  7,  80),  -- Champignon  (quantité spécifique : 80 g au lieu de 40 g)
    (5, 18,  50),  -- Parmesan
    (5, 20,   1),  -- Poivre
    (5, 16,  10),  -- Olive noire (quantité spécifique : 10 g au lieu de 20 g)
    (5, 17,  10),  -- Olive verte (quantité spécifique : 10 g au lieu de 20 g)

    -- 6. Hawaienne (9 ingrédients)
    (6,  5, 200),  -- Base Tomate
    (6, 25,  50),  -- Mozarella
    (6,  9,  20),  -- Cresson
    (6,  4,  80),  -- Bacon
    (6,  2,  40),  -- Ananas
    (6, 19,   2),  -- Piment
    (6, 18,  50),  -- Parmesan
    (6, 20,   1),  -- Poivre
    (6, 16,  20),  -- Olive noire

    -- 7. Américaine (8 ingrédients)
    (7,  5, 200),  -- Base Tomate
    (7, 25,  50),  -- Mozarella
    (7,  9,  20),  -- Cresson
    (7,  4,  80),  -- Bacon
    (7, 21,  40),  -- Pomme de terre (quantité spécifique : 40 g au lieu de 80 g)
    (7, 18,  50),  -- Parmesan
    (7, 20,   1),  -- Poivre
    (7, 16,  20),  -- Olive noire

    -- 8. Paysanne (12 ingrédients)
    (8,  6, 200),  -- Base crème
    (8,  8,  50),  -- Chevre
    (8,  9,  20),  -- Cresson
    (8, 21,  80),  -- Pomme de terre
    (8, 13,  80),  -- Jambon fumé
    (8,  1,   2),  -- Ail
    (8,  3,  20),  -- Artichaut
    (8,  7,  40),  -- Champignon
    (8, 18,  50),  -- Parmesan
    (8, 20,   1),  -- Poivre
    (8, 16,  20),  -- Olive noire
    (8, 14,  50);  -- Oeuf

COMMIT;
