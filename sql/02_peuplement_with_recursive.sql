-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/02_peuplement_with_recursive.sql
-- Objet : Peuplement reproductible par CTE récursive (>= 100 lignes par table)
-- ============================================================================

USE littoral_express;
SET SESSION cte_max_recursion_depth = 1000;

-- 1. AGENCE (100 lignes)
INSERT INTO AGENCE (nom, adresse, ville, telephone)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    CONCAT('Agence LittoralExpress #', LPAD(n, 3, '0')),
    CONCAT('Quartier Gare Routiere Bloc ', n),
    ELT(1 + (n MOD 4), 'Douala', 'Yaounde', 'Bafoussam', 'Kribi'),
    CONCAT('+23769000', LPAD(n, 4, '0'))
FROM seq;

-- 2. EMPLOYE (120 lignes)
INSERT INTO EMPLOYE (id_agence, nom, prenom, role, email, telephone, salaire, date_embauche)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 120
)
SELECT
    1 + (n MOD 100),
    CONCAT('EmployeNom_', LPAD(n, 3, '0')),
    CONCAT('Prenom_', LPAD(n, 3, '0')),
    ELT(1 + (n MOD 4), 'AGENT_GUICHET', 'CHEF_AGENCE', 'REGULATEUR', 'COMPTABLE'),
    CONCAT('employe', n, '@littoralexpress.cm'),
    CONCAT('+23767010', LPAD(n, 4, '0')),
    180000 + ((n MOD 10) * 25000),
    DATE_ADD('2022-01-10', INTERVAL n DAY)
FROM seq;

-- 3. TYPE_BUS (100 lignes)
INSERT INTO TYPE_BUS (nom, capacite, description)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    CONCAT('Modele_Bus_', LPAD(n, 3, '0')),
    CASE WHEN n MOD 2 = 0 THEN 30 ELSE 50 END,
    CONCAT('Configuration interurbaine serie ', n)
FROM seq;

-- 4. BUS (100 lignes)
INSERT INTO BUS (id_agence, id_type_bus, immatriculation, annee_fabrication, statut_bus)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    n,
    n,
    CONCAT('LT-', LPAD(100 + n, 3, '0'), '-EX'),
    2018 + (n MOD 7),
    'EN_SERVICE'
FROM seq;

-- 5. SIEGE (150 lignes : 30 sièges sur les 5 premiers types de bus)
INSERT INTO SIEGE (id_type_bus, numero_siege, rangee, categorie)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 150
)
SELECT
    1 + ((n - 1) DIV 30),
    CONCAT('S', LPAD(1 + ((n - 1) MOD 30), 2, '0')),
    1 + (((n - 1) MOD 30) DIV 4),
    CASE WHEN ((n - 1) MOD 30) < 6 THEN 'VIP' ELSE 'STANDARD' END
FROM seq;

-- 6. LIGNE (100 lignes)
INSERT INTO LIGNE (ville_depart, ville_arrivee, distance, duree_estimee)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    ELT(1 + (n MOD 4), 'Douala', 'Yaounde', 'Bafoussam', 'Kribi'),
    ELT(1 + ((n + 1) MOD 4), 'Douala', 'Yaounde', 'Bafoussam', 'Kribi'),
    170 + ((n MOD 5) * 40),
    180 + ((n MOD 5) * 35)
FROM seq;

-- 7. TARIF_LIGNE (100 lignes)
INSERT INTO TARIF_LIGNE (id_ligne, classe, prix)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    n,
    CASE WHEN n MOD 3 = 0 THEN 'VIP' ELSE 'STANDARD' END,
    CASE WHEN n MOD 3 = 0 THEN 10000.00 ELSE 6000.00 END
FROM seq;

-- 8. DEPART (150 lignes)
INSERT INTO DEPART (id_bus, id_ligne, date_heure_depart, date_heure_arrivee, statut_depart)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 150
)
SELECT
    1 + ((n - 1) MOD 5),
    1 + ((n - 1) MOD 100),
    DATE_ADD('2026-12-01 06:00:00', INTERVAL (n * 4) HOUR),
    DATE_ADD('2026-12-01 10:00:00', INTERVAL (n * 4) HOUR),
    'OUVERT'
FROM seq;

-- 9. CLIENT (200 lignes)
INSERT INTO CLIENT (nom, prenom, email, telephone, adresse, date_inscription)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 200
)
SELECT
    CONCAT('ClientNom_', LPAD(n, 3, '0')),
    CONCAT('ClientPrenom_', LPAD(n, 3, '0')),
    CONCAT('client', n, '@exemple-voyageur.cm'),
    CONCAT('+23765500', LPAD(n, 4, '0')),
    CONCAT('Rue ', n, ', Douala'),
    DATE_ADD('2026-01-01 08:00:00', INTERVAL n HOUR)
FROM seq;

-- 10. RESERVATION (300 lignes : 2 réservations actives distinctes par départ sur 150 départs)
INSERT INTO RESERVATION (id_client, id_siege, id_depart, id_agence, date_reservation, statut_reservation, date_expiration)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 300
)
SELECT
    1 + ((n - 1) MOD 200),
    1 + (((n - 1) DIV 150) * 5) + (((n - 1) MOD 5) * 30),
    1 + ((n - 1) MOD 150),
    1 + ((n - 1) MOD 100),
    DATE_SUB(NOW(), INTERVAL (300 - n) MINUTE),
    CASE
        WHEN n <= 200 THEN 'CONFIRMEE'
        WHEN n <= 250 THEN 'EN_ATTENTE'
        ELSE 'ANNULEE'
    END,
    CASE
        WHEN n <= 200 THEN DATE_ADD(NOW(), INTERVAL 24 HOUR)
        WHEN n <= 250 THEN DATE_SUB(NOW(), INTERVAL (n * 15) MINUTE)
        ELSE DATE_SUB(NOW(), INTERVAL 2 HOUR)
    END
FROM seq;

-- 11. PAIEMENT (200 lignes pour les 200 réservations confirmées)
INSERT INTO PAIEMENT (id_reservation, montant, date_paiement, statut)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 200
)
SELECT
    n,
    CASE WHEN (1 + ((n - 1) MOD 100)) MOD 3 = 0 THEN 10000.00 ELSE 6000.00 END,
    DATE_SUB(NOW(), INTERVAL (200 - n) MINUTE),
    'VALIDE'
FROM seq;

-- 12. ANNULATION (100 lignes sur les réservations 201 à 300)
INSERT INTO ANNULATION (id_reservation, date_annulation, motif)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    200 + n,
    DATE_SUB(NOW(), INTERVAL (100 - n) MINUTE),
    ELT(1 + (n MOD 4), 'Changement de programme', 'Retard voyageur', 'Erreur de date', 'Urgence familiale')
FROM seq;

-- 13. REMBOURSEMENT (100 lignes liées aux 100 annulations)
INSERT INTO REMBOURSEMENT (id_annulation, montant_rembourse, date_remboursement)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    n,
    4500.00,
    DATE_SUB(NOW(), INTERVAL (100 - n) MINUTE)
FROM seq;

-- 14. JOURNAL_AUDIT (125 lignes)
INSERT INTO JOURNAL_AUDIT (type_action, description, heure_action, utilisateur_habilite)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 125
)
SELECT
    ELT(1 + (n MOD 4), 'CREATION_RESERVATION', 'VALIDATION_PAIEMENT', 'ANNULATION_BILLET', 'CONTROLE_VERROU'),
    CONCAT('Operation auditee #', n, ' sur littoral_express'),
    DATE_SUB(NOW(), INTERVAL (125 - n) MINUTE),
    'systeme_littoral_express'
FROM seq;

-- 15. JOURNAL_VERROU_CONFLITS (100 lignes)
INSERT INTO JOURNAL_VERROU_CONFLITS (id_depart, id_audit, type_verrou, objet_verrou, heure_debut, heure_fin, utilisateur)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100
)
SELECT
    1 + ((n - 1) MOD 150),
    1 + ((n - 1) MOD 125),
    'ROW_LOCK_FOR_UPDATE',
    CONCAT('DEPART#', 1 + ((n - 1) MOD 150)),
    DATE_SUB(NOW(), INTERVAL (100 - n) MINUTE),
    DATE_SUB(NOW(), INTERVAL (99 - n) MINUTE),
    'agent_guichet_le@localhost'
FROM seq;
