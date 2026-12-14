param(
  [string]$Message = "Update app and web build"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "1/3 - Pushing source code to main..." -ForegroundColor Cyan
git add .
git commit -m "$Message" --allow-empty
git push origin main

Write-Host "2/3 - Building Flutter web release..." -ForegroundColor Cyan
flutter build web --release --base-href /

Write-Host "3/3 - Deploying build/web to gh-pages..." -ForegroundColor Cyan
Push-Location "build\web"
try {
  if (-not (Test-Path ".git")) {
    git init
    git checkout -b gh-pages
    git remote add origin https://github.com/abdovisualss-sketch/alnaqebb.git
  } else {
    git checkout -B gh-pages
  }
  git add .
  git commit -m "$Message" --allow-empty
  git push -f origin gh-pages
}
finally {
  Pop-Location
}

Write-Host "Done! Deployed successfully." -ForegroundColor Green