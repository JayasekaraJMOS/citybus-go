# Publishes the CityBus Go app to GitHub and turns on the web app (GitHub Pages).
# Account: JayasekaraJMOS. Run by double-clicking publish-to-github.bat.
$owner = 'JayasekaraJMOS'
$repo  = 'citybus-go'
Set-Location $PSScriptRoot

foreach ($tool in 'git', 'gh') {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
    Write-Host "Missing: $tool. Install it (git: git-scm.com, GitHub CLI: cli.github.com), then run again." -ForegroundColor Red
    exit 1
  }
}

gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Log in to GitHub as $owner (a browser window opens)..." -ForegroundColor Cyan
  gh auth login --hostname github.com --web --git-protocol https
  if ($LASTEXITCODE -ne 0) { Write-Host "GitHub login failed." -ForegroundColor Red; exit 1 }
}

if (-not (Test-Path .git)) { git init -b main | Out-Null }

git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
  git -c user.name=$owner -c "user.email=$owner@users.noreply.github.com" commit -m "CityBus Go app" | Out-Null
}

gh repo view "$owner/$repo" *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Creating public repo $owner/$repo ..." -ForegroundColor Cyan
  gh repo create "$owner/$repo" --public --description "CityBus Go - passenger, conductor and admin app"
}

if (-not (git remote get-url origin 2>$null)) {
  git remote add origin "https://github.com/$owner/$repo.git"
}
git push -u origin main
if ($LASTEXITCODE -ne 0) { Write-Host "Push failed. Check the messages above." -ForegroundColor Red; exit 1 }

# Turn on GitHub Pages with GitHub Actions as the source (create, or update if it exists)
gh api -X POST "repos/$owner/$repo/pages" -f build_type=workflow *> $null
if ($LASTEXITCODE -ne 0) { gh api -X PUT "repos/$owner/$repo/pages" -f build_type=workflow *> $null }

Write-Host ""
Write-Host "Done. The first build takes about 5-10 minutes." -ForegroundColor Green
Write-Host "Web app (open on phone, then Add to Home Screen):  https://$owner.github.io/$repo/"
Write-Host "Build status and Android APK download:              https://github.com/$owner/$repo/actions"
