-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/03_transactions_et_verrous.sql
-- Objet : Transactions explicites (COMMIT/ROLLBACK), verrou FOR UPDATE,
--         prévention de double vente active et cycle annulation/remboursement
-- ============================================================================

USE littoral_express;

-- ----------------------------------------------------------------------------
-- Scénario 1 : Réservation sécurisée avec verrouillage FOR UPDATE + audit
-- ----------------------------------------------------------------------------
START TRANSACTION;

SELECT id_depart, statut_depart
FROM DEPART
WHERE id_depart = 145
FOR UPDATE;

INSERT INTO RESERVATION (id_client, id_siege, id_depart, id_agence, date_reservation, statut_reservation, date_expiration)
VALUES (12, 145, 145, 1, NOW(), 'EN_ATTENTE', DATE_ADD(NOW(), INTERVAL 30 MINUTE));

SET @new_res_id = LAST_INSERT_ID();

INSERT INTO JOURNAL_AUDIT (type_action, description, heure_action, utilisateur_habilite)
VALUES ('CREATION_RESERVATION', CONCAT('Reservation #', @new_res_id, ' creee avec verrou FOR UPDATE'), NOW(), 'agent_guichet_le@localhost');

COMMIT;

-- ----------------------------------------------------------------------------
-- Scénario 2 : Tentative de double réservation active sur le même siège/départ
-- Déclenche Error Code: 1062 (Duplicate entry ... for key 'uq_reservation_depart_siege_actif')
-- ----------------------------------------------------------------------------
START TRANSACTION;

-- L'instruction suivante échoue sur uq_reservation_depart_siege_actif si (145, 145) est actif :
-- INSERT INTO RESERVATION (id_client, id_siege, id_depart, id_agence, date_reservation, statut_reservation, date_expiration)
-- VALUES (25, 145, 145, 2, NOW(), 'EN_ATTENTE', DATE_ADD(NOW(), INTERVAL 30 MINUTE));

ROLLBACK;

-- ----------------------------------------------------------------------------
-- Scénario 3 : Annulation + Remboursement + Audit atomique
-- ----------------------------------------------------------------------------
START TRANSACTION;

SELECT id_reservation, statut_reservation
FROM RESERVATION
WHERE id_reservation = @new_res_id
FOR UPDATE;

UPDATE RESERVATION
SET statut_reservation = 'ANNULEE'
WHERE id_reservation = @new_res_id;

INSERT INTO ANNULATION (id_reservation, date_annulation, motif)
VALUES (@new_res_id, NOW(), 'Annulation client avant depart');

SET @new_annul_id = LAST_INSERT_ID();

INSERT INTO REMBOURSEMENT (id_annulation, montant_rembourse, date_remboursement)
VALUES (@new_annul_id, 5000.00, NOW());

INSERT INTO JOURNAL_AUDIT (type_action, description, heure_action, utilisateur_habilite)
VALUES ('ANNULATION_REMBOURSEMENT', CONCAT('Annulation #', @new_annul_id, ' et remboursement valides'), NOW(), 'agent_guichet_le@localhost');

COMMIT;
