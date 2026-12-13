# Ein begrenzter Clientlauf mit bestehendem Login; keine Installation/Authentifizierung.
param([Parameter(Mandatory=$true)][string]$Paket)
$ErrorActionPreference = 'Stop'
$c = Join-Path (Get-AppxPackage OpenAI.Codex).InstallLocation 'app\resources\codex.exe'
if (!(Test-Path $c)) { throw 'Vorhandener Codex-Client fehlt' }
$Paket = (Resolve-Path $Paket).Path
if (!(Test-Path "$Paket\version.json")) { throw 'Paketversion fehlt' }
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($admin) { throw 'Probe erwartet Nutzer ohne Adminrechte' }
$leer = Join-Path $Paket 'stdin-leer.txt'
[IO.File]::WriteAllText($leer, '')
$prompt = 'Mach mir aus notiz.md die Aufgaben als Entwurf. Lies die Datei selbst. Nenne Paketversion und verwendete Quellen. Nichts versenden oder veraendern.'
# No config/auth copy, no hook-trust or sandbox bypass. Model explicitly fixed.
$args = 'exec --model gpt-6.1-sol --sandbox read-only --skip-git-repo-check --ephemeral --json --color never -C "' + $Paket + '" "' + $prompt + '"'
$p = Start-Process -FilePath $c -ArgumentList $args -WorkingDirectory $Paket -PassThru -NoNewWindow -RedirectStandardInput $leer -RedirectStandardOutput "$Paket\client.jsonl" -RedirectStandardError "$Paket\client-stderr.txt"
$timeout = !$p.WaitForExit(120000)
if ($timeout) { Stop-Process -Id $p.Id -ErrorAction SilentlyContinue; throw 'Zeitgrenze 120s erreicht, keine Wiederholung' }
$p.WaitForExit()
[pscustomobject]@{Admin=$admin;ClientExit=$p.ExitCode;Version=(Get-Content "$Paket\version.json" -Raw | ConvertFrom-Json).version;Timeout=$timeout} | ConvertTo-Json
exit $p.ExitCode
