-- ============================================================================
-- Projet : LittoralExpress (Thème 8 — Billetterie de transport interurbain)
-- Fichier : sql/01_schema_littoral_express.sql
-- SGBD : MySQL 8.0 / Moteur transactionnel InnoDB / Encodage utf8mb4_unicode_ci
-- ============================================================================

DROP DATABASE IF EXISTS littoral_express;
CREATE DATABASE littoral_express
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE littoral_express;

-- 1. AGENCE
CREATE TABLE AGENCE (
    id_agence INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    adresse VARCHAR(200) NOT NULL,
    ville VARCHAR(80) NOT NULL,
    telephone VARCHAR(30) NOT NULL
) ENGINE=InnoDB;

-- 2. EMPLOYE
CREATE TABLE EMPLOYE (
    id_employe INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_agence INT UNSIGNED NOT NULL,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    role VARCHAR(60) NOT NULL,
    email VARCHAR(150) NOT NULL,
    telephone VARCHAR(30) NOT NULL,
    salaire DECIMAL(12,2) NOT NULL CHECK (salaire >= 0),
    date_embauche DATE NOT NULL,
    CONSTRAINT uq_employe_email UNIQUE (email),
    CONSTRAINT fk_employe_agence FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. TYPE_BUS
CREATE TABLE TYPE_BUS (
    id_type_bus INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    capacite INT UNSIGNED NOT NULL CHECK (capacite > 0),
    description VARCHAR(255) NULL,
    CONSTRAINT uq_type_bus_nom UNIQUE (nom)
) ENGINE=InnoDB;

-- 4. BUS
CREATE TABLE BUS (
    id_bus INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_agence INT UNSIGNED NOT NULL,
    id_type_bus INT UNSIGNED NOT NULL,
    immatriculation VARCHAR(30) NOT NULL,
    annee_fabrication YEAR NOT NULL,
    statut_bus ENUM('EN_SERVICE', 'MAINTENANCE', 'HORS_SERVICE') NOT NULL DEFAULT 'EN_SERVICE',
    CONSTRAINT uq_bus_immat UNIQUE (immatriculation),
    CONSTRAINT fk_bus_agence FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bus_type FOREIGN KEY (id_type_bus) REFERENCES TYPE_BUS(id_type_bus)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. SIEGE
CREATE TABLE SIEGE (
    id_siege INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_type_bus INT UNSIGNED NOT NULL,
    numero_siege VARCHAR(10) NOT NULL,
    rangee INT UNSIGNED NOT NULL,
    categorie ENUM('STANDARD', 'VIP', 'FENETRE', 'COULOIR') NOT NULL DEFAULT 'STANDARD',
    CONSTRAINT uq_type_num_siege UNIQUE (id_type_bus, numero_siege),
    CONSTRAINT fk_siege_type_bus FOREIGN KEY (id_type_bus) REFERENCES TYPE_BUS(id_type_bus)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. LIGNE
CREATE TABLE LIGNE (
    id_ligne INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ville_depart VARCHAR(80) NOT NULL,
    ville_arrivee VARCHAR(80) NOT NULL,
    distance DECIMAL(8,2) NOT NULL CHECK (distance > 0),
    duree_estimee INT UNSIGNED NOT NULL CHECK (duree_estimee > 0)
) ENGINE=InnoDB;

-- 7. TARIF_LIGNE
CREATE TABLE TARIF_LIGNE (
    id_tarif INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_ligne INT UNSIGNED NOT NULL,
    classe ENUM('STANDARD', 'VIP') NOT NULL DEFAULT 'STANDARD',
    prix DECIMAL(10,2) NOT NULL CHECK (prix > 0),
    CONSTRAINT fk_tarif_ligne FOREIGN KEY (id_ligne) REFERENCES LIGNE(id_ligne)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. DEPART
CREATE TABLE DEPART (
    id_depart INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_bus INT UNSIGNED NOT NULL,
    id_ligne INT UNSIGNED NOT NULL,
    date_heure_depart DATETIME NOT NULL,
    date_heure_arrivee DATETIME NOT NULL,
    statut_depart ENUM('OUVERT', 'COMPLET', 'EN_COURS', 'TERMINE', 'ANNULE') NOT NULL DEFAULT 'OUVERT',
    CONSTRAINT fk_depart_bus FOREIGN KEY (id_bus) REFERENCES BUS(id_bus)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_depart_ligne FOREIGN KEY (id_ligne) REFERENCES LIGNE(id_ligne)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 9. CLIENT
CREATE TABLE CLIENT (
    id_client INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    email VARCHAR(150) NOT NULL,
    telephone VARCHAR(30) NOT NULL,
    adresse VARCHAR(200) NULL,
    date_inscription DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_client_telephone UNIQUE (telephone)
) ENGINE=InnoDB;

-- 10. RESERVATION (avec colonne générée stockée siege_actif_verrou anti-double vente active)
CREATE TABLE RESERVATION (
    id_reservation INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_client INT UNSIGNED NOT NULL,
    id_siege INT UNSIGNED NOT NULL,
    id_depart INT UNSIGNED NOT NULL,
    id_agence INT UNSIGNED NOT NULL,
    date_reservation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut_reservation ENUM('EN_ATTENTE', 'CONFIRMEE', 'ANNULEE', 'EXPIREE') NOT NULL DEFAULT 'EN_ATTENTE',
    date_expiration DATETIME NOT NULL,
    siege_actif_verrou TINYINT GENERATED ALWAYS AS (
        CASE
            WHEN statut_reservation IN ('EN_ATTENTE', 'CONFIRMEE') THEN 1
            ELSE NULL
        END
    ) STORED,
    CONSTRAINT uq_reservation_depart_siege_actif UNIQUE (id_depart, id_siege, siege_actif_verrou),
    CONSTRAINT fk_res_client FOREIGN KEY (id_client) REFERENCES CLIENT(id_client)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_siege FOREIGN KEY (id_siege) REFERENCES SIEGE(id_siege)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_depart FOREIGN KEY (id_depart) REFERENCES DEPART(id_depart)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_agence FOREIGN KEY (id_agence) REFERENCES AGENCE(id_agence)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 11. PAIEMENT
CREATE TABLE PAIEMENT (
    id_paiement INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_reservation INT UNSIGNED NOT NULL,
    montant DECIMAL(10,2) NOT NULL CHECK (montant > 0),
    date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut ENUM('VALIDE', 'ECHOUE', 'EN_ATTENTE') NOT NULL DEFAULT 'VALIDE',
    CONSTRAINT fk_paiement_res FOREIGN KEY (id_reservation) REFERENCES RESERVATION(id_reservation)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 12. ANNULATION
CREATE TABLE ANNULATION (
    id_annulation INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_reservation INT UNSIGNED NOT NULL,
    date_annulation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motif VARCHAR(255) NOT NULL,
    CONSTRAINT uq_annulation_res UNIQUE (id_reservation),
    CONSTRAINT fk_annulation_res FOREIGN KEY (id_reservation) REFERENCES RESERVATION(id_reservation)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 13. REMBOURSEMENT
CREATE TABLE REMBOURSEMENT (
    id_remboursement INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_annulation INT UNSIGNED NOT NULL,
    montant_rembourse DECIMAL(10,2) NOT NULL CHECK (montant_rembourse >= 0),
    date_remboursement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_remb_annulation UNIQUE (id_annulation),
    CONSTRAINT fk_remb_annulation FOREIGN KEY (id_annulation) REFERENCES ANNULATION(id_annulation)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 14. JOURNAL_AUDIT
CREATE TABLE JOURNAL_AUDIT (
    id_audit INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    type_action VARCHAR(60) NOT NULL,
    description TEXT NOT NULL,
    heure_action DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    utilisateur_habilite VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 15. JOURNAL_VERROU_CONFLITS
CREATE TABLE JOURNAL_VERROU_CONFLITS (
    id_journal_verrou INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_depart INT UNSIGNED NULL,
    id_audit INT UNSIGNED NULL,
    type_verrou VARCHAR(60) NOT NULL,
    objet_verrou VARCHAR(120) NOT NULL,
    heure_debut DATETIME NOT NULL,
    heure_fin DATETIME NULL,
    utilisateur VARCHAR(100) NOT NULL,
    CONSTRAINT fk_verrou_depart FOREIGN KEY (id_depart) REFERENCES DEPART(id_depart)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_verrou_audit FOREIGN KEY (id_audit) REFERENCES JOURNAL_AUDIT(id_audit)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;
