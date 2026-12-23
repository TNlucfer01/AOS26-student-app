# AOS26: every check a pull request must pass. GitHub runs this same file
# (.github/workflows/AOS26-app-checks.yml), so it can't differ from your PC.
# Usage (from aos_student_app/):
#   .\tool\check.ps1            # guardrails + format + analyze + tests
#   .\tool\check.ps1 -SkipTests # fast: everything but the tests
param([switch]$SkipTests)

$ErrorActionPreference = 'Stop'

# Fails when a Dart file whose path matches $In contains $Pattern.
function Assert-NoMatch([string]$In, [string]$Pattern, [string]$Message) {
  $files = Get-ChildItem -Recurse -File -Path lib -Filter '*.dart' |
    Where-Object { $_.FullName.Replace('\', '/') -match $In -and $_.Name -ne 'auth_gate.dart' }
  if (-not $files) { throw "Guardrail '$In' matches no files; fix its path." }
  $hits = Select-String -Path $files.FullName -Pattern $Pattern
  if ($hits) {
    $hits | ForEach-Object { Write-Host "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Red }
    throw $Message
  }
}

function Invoke-Check([scriptblock]$Command) {
  Write-Host "> $Command"
  & $Command
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

# The layers of docs/adr/AOS26-0001-app-structure.md.
$widgets = '/lib/ui/(core/ui|.+/widgets)/'
Assert-NoMatch $widgets 'api_exception\.dart' 'Widget files must not import api_exception.dart.'
Assert-NoMatch $widgets 'data/repositories/' 'Widget files must not import data/repositories/.'
Assert-NoMatch $widgets 'on(Pressed|Tap): (widget\.)?viewModel\.\w+,' 'A screen action is a Command: use viewModel.<action>.execute.'
# Only the typed errors may be named; everything else goes through a repository.
Assert-NoMatch '/lib/(ui/.+/view_models|routing)/' 'data/services/(?!api/api_exception\.dart)' 'View models and the router talk to repositories, not to services.'
Assert-NoMatch '/lib/(domain|data)/' "import '.*\bui/" 'lib/domain and lib/data must not import from lib/ui.'
Assert-NoMatch '/lib/ui/' 'Something went wrong\. Please try again\.' `
  'Use defaultErrorMessage from lib/utils/command.dart or command.errorMessage.'
# Two features that import each other can't change apart: what they share goes in ui/core/.
$imports = Get-ChildItem -Recurse -File -Path lib/ui -Filter '*.dart' | ForEach-Object {
  $from = ($_.FullName.Replace('\', '/') -split '/lib/ui/')[1].Split('/')[0]
  Select-String -Path $_.FullName -Pattern "import '(?:\.\./)+(\w+)/(?:view_models|widgets)/" |
    ForEach-Object { "$from>$($_.Matches[0].Groups[1].Value)" }
} | Sort-Object -Unique
foreach ($pair in $imports) {
  $a, $b = $pair.Split('>')
  if ($a -ne $b -and $imports -contains "$b>$a") {
    throw "lib/ui/$a and lib/ui/$b import each other: move the shared widget to lib/ui/core/ui/."
  }
}
if (-not (Select-String -Path 'android/app/src/main/AndroidManifest.xml' -Pattern 'android\.permission\.INTERNET')) {
  throw 'android/app/src/main/AndroidManifest.xml must declare android.permission.INTERNET for release APKs.'
}

# Not '.': after an app build, build/ has paths too long for Windows.
Invoke-Check { dart format --output=none --set-exit-if-changed lib test testing tool }
Invoke-Check { flutter analyze }
if (-not $SkipTests) {
  Invoke-Check { flutter test --reporter failures-only }
  # Draws every screen, also on a small phone with very large letters: fails
  # when something doesn't fit.
  Invoke-Check { flutter test --reporter failures-only --update-goldens tool/draw_screens_test.dart }
}

Write-Host 'All checks passed.' -ForegroundColor Green
