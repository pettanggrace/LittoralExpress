-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/04_isolation_et_deadlock.sql
-- Objet : Comparaison REPEATABLE READ vs READ COMMITTED, reproduction d'un
--         Deadlock (Error 1213), diagnostic et correction par ordre canonique
-- ============================================================================

USE littoral_express;

-- ============================================================================
-- PARTIE A : Comparaison des niveaux d'isolation (exécuter sur 2 onglets/sessions)
-- ============================================================================

-- [Session A - Onglet 1 : REPEATABLE READ]
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT id_depart, statut_depart FROM DEPART WHERE id_depart = 145 FOR UPDATE;
-- Attendre que Session B lance son UPDATE (mise en attente du verrou), puis :
COMMIT;

-- [Session B - Onglet 2 : REPEATABLE READ]
-- SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- START TRANSACTION;
-- UPDATE DEPART SET statut_depart = 'OUVERT' WHERE id_depart = 145;
-- COMMIT;

-- [Test sous READ COMMITTED]
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT id_depart, statut_depart FROM DEPART WHERE id_depart = 145 FOR UPDATE;
COMMIT;

-- ============================================================================
-- PARTIE B : Reproduction d'un Deadlock (verrouillage en ordre inverse)
-- ============================================================================

-- [Session A - Onglet 1]
-- START TRANSACTION;
-- SELECT * FROM DEPART WHERE id_depart = 50 FOR UPDATE;
-- -- Attendre 2 secondes puis :
-- SELECT * FROM DEPART WHERE id_depart = 51 FOR UPDATE;
-- COMMIT;

-- [Session B - Onglet 2]
-- START TRANSACTION;
-- SELECT * FROM DEPART WHERE id_depart = 51 FOR UPDATE;
-- -- Attendre 2 secondes puis :
-- SELECT * FROM DEPART WHERE id_depart = 50 FOR UPDATE; -- -> Error Code: 1213 Deadlock found
-- COMMIT;

-- Diagnostic InnoDB et journalisation de l'incident :
SHOW ENGINE INNODB STATUS;

INSERT INTO JOURNAL_VERROU_CONFLITS
    (id_depart, id_audit, type_verrou, objet_verrou, heure_debut, heure_fin, utilisateur)
VALUES
    (50, NULL, 'DEADLOCK', 'DEPART#50 <-> DEPART#51', NOW(), NOW(), 'session_test_workbench');

-- ============================================================================
-- PARTIE C : Solution anti-deadlock (verrouillage dans l'ordre croissant des ID)
-- ============================================================================
START TRANSACTION;
SELECT * FROM DEPART WHERE id_depart IN (50, 51) ORDER BY id_depart ASC FOR UPDATE;
-- Traitements métier sur les départs 50 et 51 dans un ordre déterministe
COMMIT;
