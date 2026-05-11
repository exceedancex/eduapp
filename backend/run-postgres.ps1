$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectRoot

function Resolve-Executable {
    param(
        [string[]]$CommandNames,
        [string[]]$FallbackPatterns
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

    throw "Could not find any executable for: $($CommandNames -join ', ')"
}

& "$projectRoot\setup-postgres.ps1"
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$java = Resolve-Executable -CommandNames @('java') -FallbackPatterns @(
    'C:\Program Files\Java\*\bin\java.exe',
    'C:\Program Files\Eclipse Adoptium\*\bin\java.exe',
    'C:\Program Files\Microsoft\jdk*\bin\java.exe',
    "$env:LOCALAPPDATA\Programs\Eclipse Adoptium\*\bin\java.exe"
)

$maven = Resolve-Executable -CommandNames @('mvnd', 'mvn') -FallbackPatterns @(
    'C:\Program Files\maven\bin\mvnd.cmd',
    'C:\Program Files\maven\bin\mvn.cmd',
    'C:\apache-maven*\bin\mvn.cmd',
    "$env:ProgramData\chocolatey\bin\mvn.cmd",
    "$env:USERPROFILE\scoop\apps\maven\current\bin\mvn.cmd"
)

Write-Host "Using Java: $java"
Write-Host "Using Maven: $maven"

& $maven package -DskipTests
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

& $java -jar target\eduportal-backend-0.0.1-SNAPSHOT.jar