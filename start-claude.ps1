# Loads variables from .env into this process, then starts Claude Code.
# .mcp.json reads ${DATABRICKS_HOST} and ${DATABRICKS_TOKEN} from the environment.
# Usage (from this folder):  .\start-claude.ps1
$envFile = Join-Path $PSScriptRoot '.env'
if (-not (Test-Path $envFile)) { Write-Error ".env not found at $envFile"; exit 1 }

Get-Content $envFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -eq '' -or $line.StartsWith('#')) { return }
    if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        $name = $Matches[1]
        $value = $Matches[2].Trim().Trim('"').Trim("'")
        Set-Item -Path "Env:$name" -Value $value
    }
}

foreach ($required in 'DATABRICKS_HOST', 'DATABRICKS_TOKEN') {
    if (-not (Get-Item "Env:$required" -ErrorAction SilentlyContinue)) {
        Write-Error "$required is missing from .env"; exit 1
    }
}

# .mcp.json adds https:// itself, so accept the host with or without it.
$env:DATABRICKS_HOST = $env:DATABRICKS_HOST -replace '^https?://', '' -replace '/+$', ''

Set-Location $PSScriptRoot
claude @args
