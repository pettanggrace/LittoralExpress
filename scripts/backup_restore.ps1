# ============================================================================
# Projet : LittoralExpress (Thème 8)
# Fichier : scripts/backup_restore.ps1
# Objet : Sauvegarde logique (mysqldump) et restauration chronométrées (PowerShell)
# ============================================================================

param(
    [string]$DbUser = "root",
    [string]$DbName = "littoral_express",
    [string]$BackupFile = ".ackup_littoral_express.sql"
)

Write-Host "=== 1. Sauvegarde logique de la base '$DbName' vers '$BackupFile' ===" -ForegroundColor Cyan
$backupTime = Measure-Command {
    mysqldump.exe -u $DbUser -p --routines --triggers --single-transaction $DbName > $BackupFile
}
Write-Host ("Duree de sauvegarde : {0:N4} secondes" -f $backupTime.TotalSeconds) -ForegroundColor Green

Write-Host "`n=== 2. Restauration complete de '$DbName' depuis '$BackupFile' ===" -ForegroundColor Cyan
$restoreTime = Measure-Command {
    Get-Content $BackupFile | mysql.exe -u $DbUser -p $DbName
}
Write-Host ("Duree de restauration : {0:N4} secondes" -f $restoreTime.TotalSeconds) -ForegroundColor Green
