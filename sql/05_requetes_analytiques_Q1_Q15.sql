-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/05_requetes_analytiques_Q1_Q15.sql
-- Objet : Catalogue des 15 requêtes SQL avancées commentées
-- ============================================================================

USE littoral_express;

-- Q1 : Taux d'occupation et places restantes par départ actif
SELECT
    d.id_depart,
    l.ville_depart,
    l.ville_arrivee,
    d.date_heure_depart,
    tb.capacite,
    COUNT(r.id_reservation) AS places_occupees,
    (tb.capacite - COUNT(r.id_reservation)) AS places_restantes,
    ROUND((COUNT(r.id_reservation) / tb.capacite) * 100, 2) AS taux_occupation_pct
FROM DEPART d
JOIN LIGNE l ON l.id_ligne = d.id_ligne
JOIN BUS b ON b.id_bus = d.id_bus
JOIN TYPE_BUS tb ON tb.id_type_bus = b.id_type_bus
LEFT JOIN RESERVATION r
    ON r.id_depart = d.id_depart
   AND r.statut_reservation IN ('EN_ATTENTE', 'CONFIRMEE')
WHERE d.statut_depart IN ('OUVERT', 'COMPLET')
GROUP BY d.id_depart, l.ville_depart, l.ville_arrivee, d.date_heure_depart, tb.capacite
ORDER BY taux_occupation_pct DESC, d.date_heure_depart ASC;

-- Q2 : Sièges disponibles pour un départ donné (id_depart = 145) via NOT EXISTS
SELECT
    s.id_siege,
    s.numero_siege,
    s.rangee,
    s.categorie
FROM DEPART d
JOIN BUS b ON b.id_bus = d.id_bus
JOIN SIEGE s ON s.id_type_bus = b.id_type_bus
WHERE d.id_depart = 145
  AND NOT EXISTS (
      SELECT 1
      FROM RESERVATION r
      WHERE r.id_depart = d.id_depart
        AND r.id_siege = s.id_siege
        AND r.statut_reservation IN ('EN_ATTENTE', 'CONFIRMEE')
  )
ORDER BY s.rangee, s.numero_siege;

-- Q3 : Réservations EN_ATTENTE expirées et retard en minutes
SELECT
    r.id_reservation,
    r.id_depart,
    c.nom,
    c.prenom,
    c.telephone,
    a.nom AS agence,
    r.date_expiration,
    TIMESTAMPDIFF(MINUTE, r.date_expiration, NOW()) AS retard_minutes
FROM RESERVATION r
JOIN CLIENT c ON c.id_client = r.id_client
JOIN AGENCE a ON a.id_agence = r.id_agence
WHERE r.statut_reservation = 'EN_ATTENTE'
  AND r.date_expiration < NOW()
ORDER BY retard_minutes DESC;

-- Q4 : Historique consolidé par client (réservations, paiements, annulations, remboursements)
SELECT
    c.id_client,
    c.nom,
    c.prenom,
    COUNT(DISTINCT r.id_reservation) AS nb_reservations,
    COALESCE(SUM(CASE WHEN p.statut = 'VALIDE' THEN p.montant ELSE 0 END), 0) AS total_paye,
    COUNT(DISTINCT an.id_annulation) AS nb_annulations,
    COALESCE(SUM(rb.montant_rembourse), 0) AS total_rembourse
FROM CLIENT c
LEFT JOIN RESERVATION r ON r.id_client = c.id_client
LEFT JOIN PAIEMENT p ON p.id_reservation = r.id_reservation
LEFT JOIN ANNULATION an ON an.id_reservation = r.id_reservation
LEFT JOIN REMBOURSEMENT rb ON rb.id_annulation = an.id_annulation
GROUP BY c.id_client, c.nom, c.prenom
ORDER BY total_paye DESC;

-- Q5 : Départs programmés sans aucune réservation (anti-join)
SELECT
    d.id_depart,
    l.ville_depart,
    l.ville_arrivee,
    d.date_heure_depart
FROM DEPART d
JOIN LIGNE l ON l.id_ligne = d.id_ligne
LEFT JOIN RESERVATION r ON r.id_depart = d.id_depart
WHERE r.id_reservation IS NULL;

-- Q6 : Recettes brutes, remboursements et chiffre d'affaires net par agence
SELECT
    a.id_agence,
    a.nom AS agence,
    a.ville,
    COALESCE(SUM(CASE WHEN p.statut = 'VALIDE' THEN p.montant ELSE 0 END), 0) AS recettes_brutes,
    COALESCE(SUM(rb.montant_rembourse), 0) AS total_remboursements,
    (COALESCE(SUM(CASE WHEN p.statut = 'VALIDE' THEN p.montant ELSE 0 END), 0)
     - COALESCE(SUM(rb.montant_rembourse), 0)) AS ca_net
FROM AGENCE a
LEFT JOIN RESERVATION r ON r.id_agence = a.id_agence
LEFT JOIN PAIEMENT p ON p.id_reservation = r.id_reservation
LEFT JOIN ANNULATION an ON an.id_reservation = r.id_reservation
LEFT JOIN REMBOURSEMENT rb ON rb.id_annulation = an.id_annulation
GROUP BY a.id_agence, a.nom, a.ville
ORDER BY ca_net DESC;

-- Q7 : Performance financière par ligne interurbaine
SELECT
    l.id_ligne,
    l.ville_depart,
    l.ville_arrivee,
    COUNT(DISTINCT d.id_depart) AS nb_departs,
    COUNT(DISTINCT r.id_reservation) AS nb_reservations,
    COALESCE(SUM(CASE WHEN p.statut = 'VALIDE' THEN p.montant ELSE 0 END), 0) AS ca_ligne
FROM LIGNE l
LEFT JOIN DEPART d ON d.id_ligne = l.id_ligne
LEFT JOIN RESERVATION r ON r.id_depart = d.id_depart
LEFT JOIN PAIEMENT p ON p.id_reservation = r.id_reservation
GROUP BY l.id_ligne, l.ville_depart, l.ville_arrivee
ORDER BY ca_ligne DESC;

-- Q8 : Contrôle d'écart entre le tarif de référence et le montant payé
SELECT
    p.id_paiement,
    r.id_reservation,
    l.ville_depart,
    l.ville_arrivee,
    tl.classe,
    tl.prix AS tarif_reference,
    p.montant AS montant_paye,
    (p.montant - tl.prix) AS ecart
FROM PAIEMENT p
JOIN RESERVATION r ON r.id_reservation = p.id_reservation
JOIN DEPART d ON d.id_depart = r.id_depart
JOIN LIGNE l ON l.id_ligne = d.id_ligne
JOIN TARIF_LIGNE tl ON tl.id_ligne = l.id_ligne
WHERE p.statut = 'VALIDE'
  AND p.montant <> tl.prix;

-- Q9 : Masse salariale et effectifs par agence et rôle avec WITH ROLLUP
SELECT
    COALESCE(a.nom, 'TOTAL_GENERAL') AS agence,
    COALESCE(e.role, 'SOUS_TOTAL_AGENCE') AS role,
    COUNT(e.id_employe) AS effectif,
    SUM(e.salaire) AS masse_salariale
FROM AGENCE a
JOIN EMPLOYE e ON e.id_agence = a.id_agence
GROUP BY a.nom, e.role WITH ROLLUP;

-- Q10 : Répartition des annulations par motif et part en pourcentage
SELECT
    an.motif,
    COUNT(*) AS nb_annulations,
    ROUND((COUNT(*) * 100.0) / NULLIF((SELECT COUNT(*) FROM ANNULATION), 0), 2) AS part_pct
FROM ANNULATION an
GROUP BY an.motif
ORDER BY nb_annulations DESC;

-- Q11 : Classement DENSE_RANK des agences par CA net au sein de chaque ville
WITH ca_agences AS (
    SELECT
        a.id_agence,
        a.nom AS agence,
        a.ville,
        COALESCE(SUM(CASE WHEN p.statut = 'VALIDE' THEN p.montant ELSE 0 END), 0)
        - COALESCE(SUM(rb.montant_rembourse), 0) AS ca_net
    FROM AGENCE a
    LEFT JOIN RESERVATION r ON r.id_agence = a.id_agence
    LEFT JOIN PAIEMENT p ON p.id_reservation = r.id_reservation
    LEFT JOIN ANNULATION an ON an.id_reservation = r.id_reservation
    LEFT JOIN REMBOURSEMENT rb ON rb.id_annulation = an.id_annulation
    GROUP BY a.id_agence, a.nom, a.ville
)
SELECT
    ville,
    agence,
    ca_net,
    DENSE_RANK() OVER (PARTITION BY ville ORDER BY ca_net DESC) AS rang_ville
FROM ca_agences
ORDER BY ville, rang_ville, agence;

-- Q12 : Chiffre d'affaires journalier et cumul progressif (SUM OVER)
SELECT
    DATE(p.date_paiement) AS jour,
    SUM(p.montant) AS ca_jour,
    SUM(SUM(p.montant)) OVER (ORDER BY DATE(p.date_paiement)) AS ca_cumule
FROM PAIEMENT p
WHERE p.statut = 'VALIDE'
GROUP BY DATE(p.date_paiement)
ORDER BY jour;

-- Q13 : Intervalle en heures entre deux départs consécutifs sur une même ligne (LAG)
SELECT
    d.id_ligne,
    l.ville_depart,
    l.ville_arrivee,
    d.id_depart,
    d.date_heure_depart,
    LAG(d.date_heure_depart) OVER (PARTITION BY d.id_ligne ORDER BY d.date_heure_depart) AS depart_precedent,
    TIMESTAMPDIFF(
        HOUR,
        LAG(d.date_heure_depart) OVER (PARTITION BY d.id_ligne ORDER BY d.date_heure_depart),
        d.date_heure_depart
    ) AS ecart_heures
FROM DEPART d
JOIN LIGNE l ON l.id_ligne = d.id_ligne
ORDER BY d.id_ligne, d.date_heure_depart;

-- Q14 : Clients fidèles ayant dépensé plus que la moyenne des clients payeurs
WITH depenses_clients AS (
    SELECT
        c.id_client,
        c.nom,
        c.prenom,
        SUM(p.montant) AS total_depense
    FROM CLIENT c
    JOIN RESERVATION r ON r.id_client = c.id_client
    JOIN PAIEMENT p ON p.id_reservation = r.id_reservation
    WHERE p.statut = 'VALIDE'
    GROUP BY c.id_client, c.nom, c.prenom
)
SELECT
    id_client,
    nom,
    prenom,
    total_depense
FROM depenses_clients
WHERE total_depense > (SELECT AVG(total_depense) FROM depenses_clients)
ORDER BY total_depense DESC;

-- Q15 : Synthèse des verrous, conflits et événements d'audit
SELECT
    jv.id_journal_verrou,
    jv.type_verrou,
    jv.objet_verrou,
    jv.id_depart,
    d.statut_depart,
    jv.heure_debut,
    jv.heure_fin,
    jv.utilisateur
FROM JOURNAL_VERROU_CONFLITS jv
LEFT JOIN DEPART d ON d.id_depart = jv.id_depart
ORDER BY jv.heure_debut DESC;
