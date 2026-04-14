<#
PowerShell helper script to initialize a Git repository (if needed) and push the project to a remote GitHub repo.
Usage examples (PowerShell):
  ./scripts/push-to-github.ps1 -RemoteUrl "https://github.com/DinhHuuKien/IoT.git" -Branch main -CommitMessage "Initial commit"

Notes:
- This script will NOT store your PAT. For HTTPS it will prompt Git for credentials when pushing.
- Review the list of large files ( > 100 MB ) and remove them or track with Git LFS before pushing.
- Run PowerShell as the user who owns the files.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$RemoteUrl,

    [Parameter(Mandatory=$false)]
    [string]$Branch = 'main',

    [Parameter(Mandatory=$false)]
    [string]$CommitMessage = 'Initial commit'
)

function Write-ErrAndExit($msg){
    Write-Host "ERROR: $msg" -ForegroundColor Red
    exit 1
}

# Ensure git is available
try{
    & git --version > $null 2>&1
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git is not available or returned an error.' }
} catch {
    Write-ErrAndExit 'git is not installed or not in PATH. Install Git and retry.'
}

# Move to repo root (script expects to be run from workspace root or anywhere inside)
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
try {
    $parent = Resolve-Path ".."
    Set-Location -Path $parent | Out-Null
} catch {
    # ignore, stay in current directory
}

$root = Get-Location
Write-Host "Working directory: $root"

# Detect large files (>100 MB)
$largeFiles = Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 100MB }
if ($largeFiles -and $largeFiles.Count -gt 0) {
    Write-Host "Found large files (>100 MB):" -ForegroundColor Yellow
    $largeFiles | ForEach-Object { Write-Host (" - " + $_.FullName + " (" + [math]::Round($_.Length/1MB,2) + " MB)") }
    Write-Host "`nRecommendation: remove these files from index or use Git LFS before pushing. The script will continue but push may fail if GitHub rejects large files." -ForegroundColor Yellow
    Read-Host -Prompt "Press Enter to continue or Ctrl+C to abort"
}

# Initialize repo if needed
$inside = $false
try{
    $insideOut = & git rev-parse --is-inside-work-tree 2>$null
    if ($LASTEXITCODE -eq 0 -and $insideOut -eq 'true') { $inside = $true }
} catch {}

if (-not $inside) {
    Write-Host "Initializing new git repository..."
    & git init
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git init failed' }
} else {
    Write-Host "Repository already initialized."
}

# Ensure .gitignore exists
if (-not (Test-Path -Path .gitignore)) {
    Write-Host "No .gitignore found — creating a basic .gitignore"
    $gitignoreContent = @(
        'node_modules/'
        '**/target/'
        '**/dist/'
        '.env'
        'Document/'
        '.gitattributes'
    )
    $gitignoreContent | Out-File -Encoding utf8 .gitignore
}

# Stage files
Write-Host "Staging files..."
& git add .
if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git add failed' }

# Commit (only if there is something to commit)
$hasChanges = (git status --porcelain)
if ($hasChanges) {
    Write-Host "Committing changes..."
    & git commit -m "$CommitMessage"
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git commit failed' }
} else {
    Write-Host "No changes to commit."
}

# Remote handling
if (-not $RemoteUrl) {
    $RemoteUrl = Read-Host -Prompt 'Enter remote URL (e.g. https://github.com/YourUser/YourRepo.git)'
}

# Check existing origin
$existing = $null
try { $existing = & git remote get-url origin 2>$null } catch {}
if ($existing) {
    Write-Host "Remote 'origin' already set to: $existing" -ForegroundColor Cyan
    $answer = Read-Host -Prompt "Replace remote 'origin' with $RemoteUrl ? (y/N)"
    if ($answer -eq 'y' -or $answer -eq 'Y') {
        & git remote set-url origin $RemoteUrl
        if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git remote set-url failed' }
    } else {
        Write-Host "Keeping existing remote."
    }
} else {
    Write-Host "Adding remote origin -> $RemoteUrl"
    & git remote add origin $RemoteUrl
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git remote add failed' }
}

# Ensure branch
$branchExists = $false
& git rev-parse --verify $Branch 2>$null
if ($LASTEXITCODE -eq 0) { $branchExists = $true }

if ($branchExists) {
    Write-Host "Branch $Branch exists locally. Checking it out..."
    & git checkout $Branch
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit "git checkout $Branch failed" }
} else {
    Write-Host "Setting current branch name to $Branch"
    & git branch -M $Branch
    if ($LASTEXITCODE -ne 0) { Write-ErrAndExit "git branch -M $Branch failed" }
}

# Push
Write-Host "Pushing to remote origin/$Branch..."
& git push -u origin $Branch
if ($LASTEXITCODE -ne 0) { Write-ErrAndExit 'git push failed. Check authentication (PAT for HTTPS) and remote permissions.' }

Write-Host "Done. Verify your repo on GitHub." -ForegroundColor Green
