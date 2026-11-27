function Write-Info($Message) {
    Write-Host "[INFO] " $Message -ForegroundColor Cyan
}

function Write-Warning($Message) {
    Write-Host "[WARNING] " $Message -ForegroundColor Yellow
}

function Write-Success($Message) {
    Write-Host "[OK] " $Message -ForegroundColor Green
}

function Write-Failure($Message) {
    Write-Host "[ERROR] " $Message -ForegroundColor Red
}