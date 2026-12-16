$ErrorActionPreference = "Stop"


# STEP 1: MYSQL CONFIGURATION

$MySqlUser = "root"
$MySqlHost = "127.0.0.1"
$MySqlPort = 3306

$MySqlExe = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"

$SourceDatabase = "waste_management"
$RestoreDatabase = "waste_management_restore_test"

$BackupDirectory = "C:\DB_Backups"


# STEP 2: CHECK MYSQL CLIENT

Write-Host ""
Write-Host "Starting database restoration..." -ForegroundColor Cyan

if (!(Test-Path -LiteralPath $MySqlExe -PathType Leaf)) {

    Write-Host "ERROR: mysql.exe was not found." -ForegroundColor Red
    exit 1
}

if ($RestoreDatabase -eq $SourceDatabase) {

    Write-Host "ERROR: Cannot overwrite original database." -ForegroundColor Red
    exit 1
}

Write-Host "MySQL client found." -ForegroundColor Green


# STEP 3: FIND LATEST BACKUP

if (!(Test-Path -LiteralPath $BackupDirectory)) {

    Write-Host "ERROR: Backup directory not found." -ForegroundColor Red
    exit 1
}

$LatestBackup = Get-ChildItem `
    -Path $BackupDirectory `
    -Filter "${SourceDatabase}_backup_*.sql" `
    -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $LatestBackup) {

    Write-Host "ERROR: No backup file found." -ForegroundColor Red
    exit 1
}

if ($LatestBackup.Length -eq 0) {

    Write-Host "ERROR: Backup file is empty." -ForegroundColor Red
    exit 1
}

$BackupPath = $LatestBackup.FullName

Write-Host ""
Write-Host "Selected backup:" -ForegroundColor Yellow
Write-Host $BackupPath


# STEP 4: CONFIRM RESTORATION

Write-Host ""
Write-Host "WARNING: The test database will be recreated." -ForegroundColor Yellow

Write-Host "Original database : $SourceDatabase"
Write-Host "Target database   : $RestoreDatabase"

$Confirmation = Read-Host "Type RESET to continue"

if ($Confirmation -ne "RESET") {

    Write-Host "Restoration cancelled." -ForegroundColor Yellow
    exit 0
}



# STEP 5: CREATE FRESH TEST DATABASE

$CreateDatabaseSQL = @"
DROP DATABASE IF EXISTS $RestoreDatabase;

CREATE DATABASE $RestoreDatabase
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_ai_ci;
"@

Write-Host ""
Write-Host "Preparing test database..." -ForegroundColor Cyan

$CreateArguments = @(
    "--host=$MySqlHost"
    "--port=$MySqlPort"
    "--user=$MySqlUser"
    "-p"
    "--execute=$CreateDatabaseSQL"
)

& $MySqlExe @CreateArguments

$CreateExitCode = $LASTEXITCODE

if ($CreateExitCode -ne 0) {

    Write-Host "ERROR: Could not create test database." -ForegroundColor Red
    exit 1
}

Write-Host "Test database created." -ForegroundColor Green


# STEP 6: RESTORE BACKUP

Write-Host ""
Write-Host "Importing backup into test database..." -ForegroundColor Cyan

$RestoreCommand = '"{0}" --host={1} --port={2} --user={3} -p --default-character-set=utf8mb4 --database={4} < "{5}"' -f `
    $MySqlExe,
    $MySqlHost,
    $MySqlPort,
    $MySqlUser,
    $RestoreDatabase,
    $BackupPath

& $env:ComSpec /d /c $RestoreCommand

$RestoreExitCode = $LASTEXITCODE

if ($RestoreExitCode -ne 0) {

    Write-Host "ERROR: Database restoration failed." -ForegroundColor Red
    exit 1
}


# STEP 7: RESTORATION SUCCESS

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "DATABASE RESTORATION SUCCESSFUL!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

Write-Host "Original database : $SourceDatabase"
Write-Host "Restored database : $RestoreDatabase"
Write-Host "Backup file       : $($LatestBackup.Name)"

Write-Host ""
Write-Host "The original database remains unchanged." -ForegroundColor Green

Write-Host "=========================================" -ForegroundColor Green
