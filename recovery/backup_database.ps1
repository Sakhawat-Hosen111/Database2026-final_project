$ErrorActionPreference = "Stop"

# MYSQL CONFIGURATION

$MySqlUser = "root"
$MySqlHost = "127.0.0.1"
$MySqlPort = 3306

$Database = "waste_management"

# Actual MySQL Server installation path
$MySqlDump = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe"

# Backup directory
$BackupDirectory = "C:\DB_Backups"


# STEP 1: CHECK MYSQLDUMP EXECUTABLE

Write-Host ""
Write-Host "Starting database backup..." -ForegroundColor Cyan

if (!(Test-Path -LiteralPath $MySqlDump -PathType Leaf)) {

    Write-Host "ERROR: mysqldump.exe was not found." -ForegroundColor Red

    Write-Host "Expected location: $MySqlDump"

    exit 1
}

Write-Host "MySQL utility found successfully." -ForegroundColor Green


# STEP 2: CREATE BACKUP DIRECTORY

if (!(Test-Path -LiteralPath $BackupDirectory)) {

    New-Item -ItemType Directory `
        -Path $BackupDirectory `
        -Force | Out-Null

    Write-Host "Backup directory created." -ForegroundColor Green
}


# STEP 3: GENERATE BACKUP FILENAME

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$BackupFile = Join-Path `
    $BackupDirectory `
    "${Database}_backup_${Timestamp}.sql"

Write-Host ""
Write-Host "Database: $Database"
Write-Host "Backup destination: $BackupFile"


# STEP 4: EXECUTE MYSQLDUMP

$Arguments = @(
    "--host=$MySqlHost"
    "--port=$MySqlPort"
    "--user=$MySqlUser"
    "-p"
    "--single-transaction"
    "--routines"
    "--triggers"
    "--events"
    "--hex-blob"
    "--default-character-set=utf8mb4"
    $Database
    "--result-file=$BackupFile"
)

Write-Host ""
Write-Host "Exporting database..." -ForegroundColor Cyan

Write-Host "Please enter your MySQL password when prompted."

try {

    & $MySqlDump @Arguments

    $ExitCode = $LASTEXITCODE

}
catch {

    Write-Host "ERROR: Backup execution failed." -ForegroundColor Red

    Write-Host $_.Exception.Message

    exit 1
}


# STEP 5: CHECK BACKUP EXECUTION

if ($ExitCode -ne 0) {

    Write-Host "ERROR: Database backup failed." -ForegroundColor Red

    if (Test-Path -LiteralPath $BackupFile) {
        Remove-Item -LiteralPath $BackupFile -Force
    }

    exit 1
}


# =====================================================
# STEP 6: VERIFY BACKUP FILE
# =====================================================

if (!(Test-Path -LiteralPath $BackupFile -PathType Leaf)) {

    Write-Host "ERROR: Backup file was not created." -ForegroundColor Red

    exit 1
}

$FileInfo = Get-Item -LiteralPath $BackupFile

if ($FileInfo.Length -eq 0) {

    Write-Host "ERROR: Backup file is empty." -ForegroundColor Red

    Remove-Item -LiteralPath $BackupFile -Force

    exit 1
}


# =====================================================
# STEP 7: DISPLAY BACKUP INFORMATION
# =====================================================

Write-Host ""

Write-Host "=========================================" -ForegroundColor Green

Write-Host "DATABASE BACKUP SUCCESSFUL!" -ForegroundColor Green

Write-Host "=========================================" -ForegroundColor Green

Write-Host ""

Write-Host "Database       : $Database"
Write-Host "MySQL User     : $MySqlUser"
Write-Host "Backup File    : $BackupFile"
Write-Host "File Size      : $($FileInfo.Length) bytes"
Write-Host "Created        : $($FileInfo.LastWriteTime)"

Write-Host ""

Write-Host "Backup completed successfully." -ForegroundColor Green

Write-Host "=========================================" -ForegroundColor Green
