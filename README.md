# LittoralExpress — Billetterie de transport interurbain (MySQL 8.0 / InnoDB)

Projet académique de base de données relationnelle (**Thème 8**) conçu pour empêcher la double vente d'un même siège sur un même départ tout en assurant la gestion transactionnelle des paiements, annulations, remboursements, expirations et analyses décisionnelles.

## Architecture du dépôt

```text
LittoralExpress/
├── README.md
├── .gitignore
├── docs/
│   ├── LittoralExpress.pdf
│   ├── LittoralExpress_Rapport_Complet_Theme8_v3.docx
│   ├── MCD_LittoralExpress.png
│   └── MLD_LittoralExpress.png
├── sql/
│   ├── 01_schema_littoral_express.sql
│   ├── 02_peuplement_with_recursive.sql
│   ├── 03_transactions_et_verrous.sql
│   ├── 04_isolation_et_deadlock.sql
│   ├── 05_requetes_analytiques_Q1_Q15.sql
│   ├── 06_optimisation_index_explain.sql
│   └── 07_securite_rbac_grants.sql
└── scripts/
    ├── backup_restore.ps1
    └── verification_volumetrie.sql
```

## Prérequis
- **MySQL Server 8.0+** (moteur transactionnel **InnoDB**, encodage `utf8mb4_unicode_ci`)
- **MySQL Workbench 8.0** ou client CLI `mysql` / `mysqldump`
- **PowerShell** (Windows) pour l'exécution de `scripts/backup_restore.ps1`

## Ordre d'exécution des scripts SQL
1. `sql/01_schema_littoral_express.sql` : création de la base `littoral_express` et des 15 tables normalisées en 3FN.
2. `sql/02_peuplement_with_recursive.sql` : insertion reproductible d'au moins 100 enregistrements fictifs par table.
3. `scripts/verification_volumetrie.sql` : vérification du nombre de lignes sur chacune des 15 tables.
4. `sql/03_transactions_et_verrous.sql` : validation des réservations avec `SELECT ... FOR UPDATE`, `COMMIT`/`ROLLBACK` et annulations/remboursements.
5. `sql/04_isolation_et_deadlock.sql` : tests multi-sessions (`REPEATABLE READ` vs `READ COMMITTED`), diagnostic et correction de deadlock.
6. `sql/05_requetes_analytiques_Q1_Q15.sql` : exécution des 15 requêtes analytiques avancées.
7. `sql/06_optimisation_index_explain.sql` : création des index composites et analyse des plans `EXPLAIN`.
8. `sql/07_securite_rbac_grants.sql` : création des profils `agent_guichet_le@localhost` et `lecteur_reporting_le@localhost`.
