param(
    [string]$Message = "Update jabatta-yonom",
    [string]$NewVersion = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$versionPath = Join-Path $PSScriptRoot "version.json"
$indexPath = Join-Path $PSScriptRoot "index.html"

if (Test-Path $versionPath) {
    $vObj = Get-Content $versionPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($NewVersion)) {
        $parts = $vObj.version.Split(".")
        $parts[2] = ([int]$parts[2] + 1).ToString()
        $NewVersion = $parts -join "."
    }
    $vObj.version = $NewVersion
    $vObj.updatedAt = (Get-Date -Format "yyyy-MM-dd")
    $vObj.notes = $Message
    $vObj | ConvertTo-Json -Depth 5 | Set-Content -Path $versionPath -Encoding UTF8

    if (Test-Path $indexPath) {
        $html = Get-Content $indexPath -Raw -Encoding UTF8
        $html = [regex]::Replace($html, "const APP_VERSION = '[^']+';", "const APP_VERSION = '$NewVersion';")
        Set-Content -Path $indexPath -Value $html -Encoding UTF8
    }
    Write-Host "Version bumped to v$NewVersion" -ForegroundColor Cyan
}

git add .
git commit -m "$Message (v$NewVersion)"
git push origin main

Write-Host ""
Write-Host "GitHub 푸시 완료! GitHub Actions가 약 30초 내에 자동 배포합니다." -ForegroundColor Green
Write-Host "최신 웹 주소: https://wonsanggo-ai.github.io/jabatta-yonom/" -ForegroundColor Yellow
