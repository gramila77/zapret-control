$ErrorActionPreference = 'Stop'
$controller = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Controller.ps1') -Encoding UTF8 -Raw
$xaml = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Main.xaml') -Encoding UTF8 -Raw
$operations = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Operations.ps1') -Encoding UTF8 -Raw
$baseline = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'baseline.json') -Encoding UTF8 -Raw
$operations = $operations.Replace('__BASELINE_JSON__',$baseline.Trim())
$newLine = $controller.IndexOf("`n")
$scriptText = $controller.Substring(0, $newLine + 1) + '$mainMarkup = @''' + "`r`n" + $xaml.TrimEnd() +
    "`r`n" + '''@' + "`r`n" + $operations + "`r`n" + $controller.Substring($newLine + 1)
$path = Join-Path $PSScriptRoot 'Zapret Control.ps1'
[IO.File]::WriteAllText($path, $scriptText, [Text.UTF8Encoding]::new($true))
$syntaxErrors = $null
[void][Management.Automation.Language.Parser]::ParseFile($path, [ref]$null, [ref]$syntaxErrors)
if ($syntaxErrors) { throw ($syntaxErrors | Out-String) }
