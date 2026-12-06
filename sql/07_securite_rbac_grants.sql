-- ============================================================================
-- Projet : LittoralExpress (Thème 8)
-- Fichier : sql/07_securite_rbac_grants.sql
-- Objet : Contrôle d'accès par profils (CREATE USER, GRANT, REVOKE, SHOW GRANTS)
-- Note : Remplacer les mots de passe d'exemple avant tout déploiement réel.
-- ============================================================================

USE littoral_express;

-- 1. Profil agent_guichet_le@localhost (exploitation guichet & réservation)
CREATE USER IF NOT EXISTS 'agent_guichet_le'@'localhost' IDENTIFIED BY 'ChangeMe_Guichet_2026!';
GRANT SELECT, INSERT, UPDATE ON littoral_express.RESERVATION TO 'agent_guichet_le'@'localhost';
GRANT SELECT, INSERT ON littoral_express.PAIEMENT TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.DEPART TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.LIGNE TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.BUS TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.SIEGE TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.CLIENT TO 'agent_guichet_le'@'localhost';
GRANT SELECT ON littoral_express.AGENCE TO 'agent_guichet_le'@'localhost';

-- 2. Profil lecteur_reporting_le@localhost (consultation & reporting BI)
CREATE USER IF NOT EXISTS 'lecteur_reporting_le'@'localhost' IDENTIFIED BY 'ChangeMe_Lecture_2026!';
GRANT SELECT ON littoral_express.* TO 'lecteur_reporting_le'@'localhost';

FLUSH PRIVILEGES;

-- 3. Vérification des privilèges attribués
SHOW GRANTS FOR 'agent_guichet_le'@'localhost';
SHOW GRANTS FOR 'lecteur_reporting_le'@'localhost';
