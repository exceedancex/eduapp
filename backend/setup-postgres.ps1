$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectRoot

function Resolve-Executable {
    param(
        [string[]]$CommandNames,
        [string[]]$FallbackPatterns,
        [string]$InstallHint
    )

    foreach ($commandName in $CommandNames) {
        $command = Get-Command $commandName -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $command) {
            return $command.Source
        }
    }

    foreach ($pattern in $FallbackPatterns) {
        $match = Get-ChildItem -Path $pattern -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $match) {
            return $match.FullName
        }
    }

    throw "$InstallHint`nCould not find any executable for: $($CommandNames -join ', ')"
}

function Get-PostgresService {
    $services = Get-Service -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -match 'postgres' -or $_.DisplayName -match 'postgres'
    } | Sort-Object Name

    if ($services) {
        return $services[0]
    }

    return $null
}

$psql = Resolve-Executable -CommandNames @('psql') -FallbackPatterns @(
    'C:\Program Files\PostgreSQL\*\bin\psql.exe',
    "$env:ProgramFiles\PostgreSQL\*\bin\psql.exe",
    "$env:LOCALAPPDATA\Programs\PostgreSQL\*\bin\psql.exe"
) -InstallHint 'PostgreSQL is not installed locally. Install the PostgreSQL server package first, not only the VS Code extension.'

$service = Get-PostgresService
if ($null -ne $service -and $service.Status -ne 'Running') {
    Write-Host "Starting PostgreSQL service: $($service.Name)"
    Start-Service -Name $service.Name
}

if (-not $env:PGHOST) {
    $env:PGHOST = 'localhost'
}
if (-not $env:PGPORT) {
    $env:PGPORT = '5432'
}
if (-not $env:PGUSER) {
    $env:PGUSER = 'postgres'
}
if (-not $env:PGPASSWORD) {
    $env:PGPASSWORD = 'postgres'
}

$databaseName = 'eduportal'

Write-Host "Using psql: $psql"
Write-Host "PostgreSQL host: $env:PGHOST"
Write-Host "PostgreSQL port: $env:PGPORT"
Write-Host "PostgreSQL user: $env:PGUSER"

$exists = & $psql -v ON_ERROR_STOP=1 -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$databaseName'"
if ($LASTEXITCODE -ne 0) {
    throw "Could not connect to PostgreSQL. Ensure the server is installed, running, and accepts the configured credentials."
}

if (($exists | Out-String).Trim() -eq '1') {
    Write-Host "Database already exists: $databaseName"
    exit 0
}

& $psql -v ON_ERROR_STOP=1 -d postgres -c "CREATE DATABASE $databaseName"
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "Created database: $databaseName"