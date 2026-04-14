# load-env.ps1 — Load .env into current PowerShell session
$envFile = Join-Path $PSScriptRoot ".env"
if (-not (Test-Path $envFile)) {
    Write-Error ".env not found at $envFile"
    exit 1
}
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
        $name = $matches[1].Trim()
        $value = $matches[2].Trim()
        # Remove surrounding quotes if present
        $value = $value -replace '^"|"$',''
        $env:${name} = $value
    }
}
Write-Host "Loaded .env into current session."