-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/06_optimisation_index_explain.sql
-- Objet : Analyse des plans d'exécution EXPLAIN et création d'index composites
-- ============================================================================

USE littoral_express;

-- 1. Plan d'exécution avant création des index composites
EXPLAIN
SELECT
    r.id_reservation,
    r.id_depart,
    c.nom,
    c.prenom,
    c.telephone,
    a.nom AS agence,
    r.date_expiration
FROM RESERVATION r
JOIN CLIENT c ON c.id_client = r.id_client
JOIN AGENCE a ON a.id_agence = r.id_agence
WHERE r.statut_reservation = 'EN_ATTENTE'
  AND r.date_expiration < NOW()
ORDER BY r.date_expiration ASC;

-- 2. Création des index composites ciblés
CREATE INDEX idx_res_statut_expiration
    ON RESERVATION (statut_reservation, date_expiration);

CREATE INDEX idx_paiement_statut_date_montant
    ON PAIEMENT (statut, date_paiement, id_reservation, montant);

CREATE INDEX idx_depart_ligne_date
    ON DEPART (id_ligne, date_heure_depart);

SHOW INDEX FROM RESERVATION;

-- 3. Mise à jour des statistiques et vérification post-indexation
ANALYZE TABLE RESERVATION, PAIEMENT, DEPART;

EXPLAIN
SELECT
    r.id_reservation,
    r.id_depart,
    c.nom,
    c.prenom,
    c.telephone,
    a.nom AS agence,
    r.date_expiration
FROM RESERVATION r
JOIN CLIENT c ON c.id_client = r.id_client
JOIN AGENCE a ON a.id_agence = r.id_agence
WHERE r.statut_reservation = 'EN_ATTENTE'
  AND r.date_expiration < NOW()
ORDER BY r.date_expiration ASC;
