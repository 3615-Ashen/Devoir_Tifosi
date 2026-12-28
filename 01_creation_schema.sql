-- =============================================================================
--  Projet  : Tifosi - Restaurant de street-food italien
--  Fichier : 01_creation_schema.sql
--  Objet   : Création de la base de données, de l'utilisateur d'administration
--            et du schéma (tables, clés, contraintes d'intégrité).
--  SGBD    : MySQL 8.0.16+ / MariaDB 10.4+ (contraintes CHECK appliquées)
--  Usage   : à exécuter avec un compte disposant des droits d'administration
--            (ex. root) :  mysql -u root -p < 01_creation_schema.sql
-- =============================================================================

SET NAMES utf8mb4;


-- -----------------------------------------------------------------------------
-- 1. Base de données
-- -----------------------------------------------------------------------------
-- La base est supprimée puis recréée afin que le script puisse être rejoué
-- sans erreur. ATTENTION : toutes les données existantes sont perdues.
DROP DATABASE IF EXISTS tifosi;

-- utf8mb4 : prise en charge complète des caractères accentués (é, è, œ...).
-- utf8mb4_unicode_ci : tri alphabétique correct en français, insensible à la
-- casse (« Base Tomate » et « base tomate » sont considérés comme identiques,
-- ce qui renforce les contraintes UNIQUE).
CREATE DATABASE tifosi
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 2. Utilisateur d'administration de la base
-- -----------------------------------------------------------------------------
-- L'utilisateur n'est autorisé à se connecter qu'en local (base hébergée en
-- local) et ses droits sont limités à la seule base tifosi : il ne peut ni
-- lire ni modifier les autres bases du serveur.
-- Le mot de passe ci-dessous est une valeur de test : il doit être changé
-- avant toute mise en service.
DROP USER IF EXISTS 'tifosi'@'localhost';
CREATE USER 'tifosi'@'localhost' IDENTIFIED BY 'Tifosi#2024!Focaccia';

GRANT ALL PRIVILEGES ON tifosi.* TO 'tifosi'@'localhost';
FLUSH PRIVILEGES;


USE tifosi;


-- -----------------------------------------------------------------------------
-- 3. Tables indépendantes (sans clé étrangère)
-- -----------------------------------------------------------------------------
-- Les tables sont créées dans l'ordre des dépendances : une table référencée
-- par une clé étrangère doit exister avant la table qui la référence.

-- Ingrédients pouvant entrer dans la composition d'une focaccia.
CREATE TABLE ingredient (
    id_ingredient INT          NOT NULL AUTO_INCREMENT,
    nom           VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_ingredient     PRIMARY KEY (id_ingredient),
    CONSTRAINT uq_ingredient_nom UNIQUE (nom),
    CONSTRAINT ck_ingredient_nom CHECK (TRIM(nom) <> '')
) ENGINE = InnoDB;

-- Focaccias proposées à la carte.
-- DECIMAL(5,2) : prix exact au centime (pas d'arrondi comme avec FLOAT).
CREATE TABLE focaccia (
    id_focaccia INT           NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)   NOT NULL,
    prix        DECIMAL(5,2)  NOT NULL,
    CONSTRAINT pk_focaccia      PRIMARY KEY (id_focaccia),
    CONSTRAINT uq_focaccia_nom  UNIQUE (nom),
    CONSTRAINT ck_focaccia_nom  CHECK (TRIM(nom) <> ''),
    CONSTRAINT ck_focaccia_prix CHECK (prix > 0)
) ENGINE = InnoDB;

-- Marques des boissons.
CREATE TABLE marque (
    id_marque INT          NOT NULL AUTO_INCREMENT,
    nom       VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_marque     PRIMARY KEY (id_marque),
    CONSTRAINT uq_marque_nom UNIQUE (nom),
    CONSTRAINT ck_marque_nom CHECK (TRIM(nom) <> '')
) ENGINE = InnoDB;

-- Clients du restaurant.
-- L'email sert d'identifiant fonctionnel : il est obligatoire et unique.
-- Le code postal est conservé en INT conformément au modèle conceptuel ; la
-- contrainte le limite aux codes postaux français (01000 à 99999). Le zéro
-- initial des départements 01 à 09 n'est pas stocké par un INT : il devra être
-- restitué à l'affichage, par exemple avec LPAD(code_postal, 5, '0').
CREATE TABLE client (
    id_client   INT           NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)   NOT NULL,
    email       VARCHAR(150)  NOT NULL,
    code_postal INT           NULL,
    CONSTRAINT pk_client             PRIMARY KEY (id_client),
    CONSTRAINT uq_client_email       UNIQUE (email),
    CONSTRAINT ck_client_nom         CHECK (TRIM(nom) <> ''),
    CONSTRAINT ck_client_email       CHECK (email LIKE '_%@_%._%'),
    CONSTRAINT ck_client_code_postal CHECK (code_postal BETWEEN 1000 AND 99999)
) ENGINE = InnoDB;


-- -----------------------------------------------------------------------------
-- 4. Tables portant une clé étrangère (associations 1,1 du modèle)
-- -----------------------------------------------------------------------------

-- Boissons.
-- Association « appartient » (boisson 1,1 — marque 0,n) : chaque boisson a
-- exactement une marque, d'où id_marque NOT NULL.
-- ON DELETE RESTRICT : impossible de supprimer une marque qui a encore des
-- boissons, ce qui évite de créer des boissons orphelines.
CREATE TABLE boisson (
    id_boisson INT          NOT NULL AUTO_INCREMENT,
    nom        VARCHAR(50)  NOT NULL,
    id_marque  INT          NOT NULL,
    CONSTRAINT pk_boisson        PRIMARY KEY (id_boisson),
    CONSTRAINT uq_boisson_nom    UNIQUE (nom),
    CONSTRAINT ck_boisson_nom    CHECK (TRIM(nom) <> ''),
    CONSTRAINT fk_boisson_marque FOREIGN KEY (id_marque)
        REFERENCES marque (id_marque)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- Menus.
-- Association « est constitué » (menu 1,1 — focaccia 0,n) : chaque menu est
-- composé d'exactement une focaccia, d'où id_focaccia NOT NULL.
-- ON DELETE RESTRICT : une focaccia utilisée dans un menu ne peut pas être
-- supprimée tant que le menu existe.
CREATE TABLE menu (
    id_menu     INT           NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)   NOT NULL,
    prix        DECIMAL(5,2)  NOT NULL,
    id_focaccia INT           NOT NULL,
    CONSTRAINT pk_menu          PRIMARY KEY (id_menu),
    CONSTRAINT uq_menu_nom      UNIQUE (nom),
    CONSTRAINT ck_menu_nom      CHECK (TRIM(nom) <> ''),
    CONSTRAINT ck_menu_prix     CHECK (prix > 0),
    CONSTRAINT fk_menu_focaccia FOREIGN KEY (id_focaccia)
        REFERENCES focaccia (id_focaccia)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;


-- -----------------------------------------------------------------------------
-- 5. Tables d'association (associations n,n du modèle)
-- -----------------------------------------------------------------------------

-- Association « comprend » : composition d'une focaccia.
-- La clé primaire composée interdit d'ajouter deux fois le même ingrédient à
-- une même focaccia. La quantité est exprimée en grammes.
-- ON DELETE CASCADE côté focaccia : supprimer une focaccia supprime sa recette.
-- ON DELETE RESTRICT côté ingrédient : un ingrédient utilisé dans une recette
-- ne peut pas être supprimé.
CREATE TABLE comprend (
    id_focaccia   INT  NOT NULL,
    id_ingredient INT  NOT NULL,
    quantite      INT  NOT NULL,
    CONSTRAINT pk_comprend            PRIMARY KEY (id_focaccia, id_ingredient),
    CONSTRAINT ck_comprend_quantite   CHECK (quantite > 0),
    CONSTRAINT fk_comprend_focaccia   FOREIGN KEY (id_focaccia)
        REFERENCES focaccia (id_focaccia)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_comprend_ingredient FOREIGN KEY (id_ingredient)
        REFERENCES ingredient (id_ingredient)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- Association « contient » : boissons proposées dans un menu.
-- ON DELETE CASCADE côté menu : supprimer un menu supprime ses liens.
-- ON DELETE RESTRICT côté boisson : une boisson proposée dans un menu ne peut
-- pas être supprimée.
CREATE TABLE contient (
    id_menu    INT  NOT NULL,
    id_boisson INT  NOT NULL,
    CONSTRAINT pk_contient         PRIMARY KEY (id_menu, id_boisson),
    CONSTRAINT fk_contient_menu    FOREIGN KEY (id_menu)
        REFERENCES menu (id_menu)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_contient_boisson FOREIGN KEY (id_boisson)
        REFERENCES boisson (id_boisson)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- Association « achete » : achats de menus par les clients.
-- date_achat est intégrée à la clé primaire pour qu'un même client puisse
-- acheter le même menu à des dates différentes (sinon un seul achat par
-- couple client/menu serait possible).
-- ON DELETE RESTRICT des deux côtés : l'historique des achats est conservé,
-- un client ou un menu ayant fait l'objet d'un achat ne peut pas être supprimé.
CREATE TABLE achete (
    id_client  INT   NOT NULL,
    id_menu    INT   NOT NULL,
    date_achat DATE  NOT NULL,
    CONSTRAINT pk_achete        PRIMARY KEY (id_client, id_menu, date_achat),
    CONSTRAINT fk_achete_client FOREIGN KEY (id_client)
        REFERENCES client (id_client)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_achete_menu   FOREIGN KEY (id_menu)
        REFERENCES menu (id_menu)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;
