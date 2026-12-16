# Lampa -> внешний плеер: обработчик ссылок lampavlc://open?p=<плеер>&t=<название>&u=<адрес>&u=...
# Значения t/u в base64url. Плеер — только из списка ниже; путь к программе ссылкой НЕ передаётся.
# Свой путь к плееру: %LOCALAPPDATA%\LampaVLC\players.txt, строки вида  mpv=D:\Apps\mpv\mpv.exe
param([string]$Link, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
function Dec([string]$s) {
  $s = $s.Replace('-', '+').Replace('_', '/')
  switch ($s.Length % 4) { 2 { $s += '==' } 3 { $s += '=' } }
  [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($s))
}
if ($Link -notmatch '^lampavlc://open/?\?(.+)$') { exit 1 }
$player = 'vlc'; $title = ''; $urls = @()
foreach ($kv in $Matches[1].Split('&')) {
  $p = $kv.Split('=', 2); if ($p.Count -ne 2) { continue }
  if ($p[0] -eq 'p') { $player = $p[1].ToLower(); continue }
  try { $v = Dec $p[1] } catch { continue }
  if ($p[0] -eq 't') { $title = ($v -replace '["\r\n]', '').Trim() }
  elseif ($p[0] -eq 'u' -and $v -match '^https?://[^\s"]+$') { $urls += $v }
}
if ($urls.Count -eq 0) { exit 1 }

$PF = $env:ProgramFiles; $PF86 = ${env:ProgramFiles(x86)}; $LA = $env:LOCALAPPDATA
$players = @{
  'vlc'       = @{ Name = 'VLC'; Exe = @('vlc.exe'); Reg = @(@('HKLM:\SOFTWARE\VideoLAN\VLC','InstallDir','vlc.exe'), @('HKLM:\SOFTWARE\WOW6432Node\VideoLAN\VLC','InstallDir','vlc.exe'))
                   Dirs = @("$PF\VideoLAN\VLC", "$PF86\VideoLAN\VLC", "$LA\Programs\VideoLAN\VLC") }
  'mpv'       = @{ Name = 'mpv'; Exe = @('mpv.exe'); Reg = @()
                   Dirs = @("$PF\mpv", "$PF86\mpv", "$LA\Programs\mpv", "$env:USERPROFILE\scoop\apps\mpv\current", "C:\mpv", "$env:ChocolateyInstall\lib\mpvio.install\tools", "$env:ChocolateyInstall\bin") }
  'mpc-hc'    = @{ Name = 'MPC-HC'; Exe = @('mpc-hc64.exe','mpc-hc.exe'); Reg = @(@('HKCU:\Software\MPC-HC\MPC-HC','ExePath',''))
                   Dirs = @("$PF\MPC-HC", "$PF86\MPC-HC", "$PF\K-Lite Codec Pack\MPC-HC64", "$PF86\K-Lite Codec Pack\MPC-HC64", "$PF86\K-Lite Codec Pack\MPC-HC") }
  'mpc-be'    = @{ Name = 'MPC-BE'; Exe = @('mpc-be64.exe','mpc-be.exe'); Reg = @(@('HKCU:\Software\MPC-BE','ExePath',''))
                   Dirs = @("$PF\MPC-BE x64", "$PF\MPC-BE", "$PF86\MPC-BE") }
  'potplayer' = @{ Name = 'PotPlayer'; Exe = @('PotPlayerMini64.exe','PotPlayerMini.exe','PotPlayer64.exe','PotPlayer.exe'); Reg = @(@('HKCU:\Software\DAUM\PotPlayerMini64','ProgramPath',''), @('HKCU:\Software\DAUM\PotPlayerMini','ProgramPath',''))
                   Dirs = @("$PF\DAUM\PotPlayer", "$PF86\DAUM\PotPlayer", "$PF\PotPlayer", "$PF86\PotPlayer") }
  'kmplayer'  = @{ Name = 'KMPlayer'; Exe = @('KMPlayer64.exe','KMPlayer.exe'); Reg = @()
                   Dirs = @("$PF\KMPlayer 64X", "$PF\KMPlayer", "$PF86\KMPlayer", "$PF86\The KMPlayer", "$PF\The KMPlayer") }
}
if (-not $players.ContainsKey($player)) { $player = 'vlc' }
$P = $players[$player]

function TP($p) { try { [bool]($p -and (Test-Path -LiteralPath $p)) } catch { $false } }
function Find-Player($id, $P) {
  # 1) свой путь из players.txt
  $cfg = if ($LA) { Join-Path $LA 'LampaPlayer\players.txt' } else { $null }
  if ($LA -and -not (TP $cfg)) { $cfg = Join-Path $LA 'LampaVLC\players.txt' }
  if (TP $cfg) {
    foreach ($l in Get-Content $cfg -Encoding UTF8) { if ($l -match "^\s*$([regex]::Escape($id))\s*=\s*(.+?)\s*$" -and (TP $Matches[1])) { return $Matches[1] } }
  }
  # 2) реестр самого плеера
  foreach ($r in $P.Reg) {
    try { $v = (Get-ItemProperty $r[0] -ErrorAction Stop).($r[1]); if ($v) { $f = if ($r[2]) { Join-Path $v $r[2] } else { $v }; if (TP $f) { return $f } } } catch {}
  }
  # 3) App Paths (туда регистрируются многие плееры)
  foreach ($e in $P.Exe) { foreach ($h in 'HKCU:', 'HKLM:') {
    try { $v = (Get-ItemProperty "$h\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\$e" -ErrorAction Stop).'(default)'; if ($v -and (TP $v.Trim('"'))) { return $v.Trim('"') } } catch {}
  } }
  # 4) стандартные папки
  foreach ($d in $P.Dirs) { foreach ($e in $P.Exe) { if ($d -and (TP ([IO.Path]::Combine($d, $e)))) { return [IO.Path]::Combine($d, $e) } } }
  # 5) PATH
  foreach ($e in $P.Exe) { $c = Get-Command $e -ErrorAction SilentlyContinue | Select-Object -First 1; if ($c) { return $c.Source } }
  return $null
}
$exe = Find-Player $player $P

switch ($player) {
  'vlc'      { $args2 = @($urls[0]); if ($title) { $args2 += ":meta-title=$title" }; if ($urls.Count -gt 1) { $args2 += $urls[1..($urls.Count - 1)] } }
  'mpv'      { $args2 = @(); if ($title) { $args2 += "--force-media-title=$title" }; $args2 += $urls }
  'kmplayer' { $args2 = @($urls[0]) }
  default    { $args2 = $urls }   # MPC-HC, MPC-BE, PotPlayer: несколько адресов — плейлист
}
$line = ($args2 | ForEach-Object { '"' + $_ + '"' }) -join ' '
if ($DryRun) { "PLAYER: $($P.Name)"; "EXE: $exe"; "ARGS: $line"; exit 0 }
$download = @{ 'vlc' = 'https://www.videolan.org/vlc/download-windows.html'; 'mpv' = 'https://github.com/shinchiro/mpv-winbuild-cmake/releases/latest'; 'mpc-hc' = 'https://github.com/clsid2/mpc-hc/releases/latest'; 'mpc-be' = 'https://github.com/Aleksoid1978/MPC-BE/releases/latest'; 'potplayer' = 'https://potplayer.tv/'; 'kmplayer' = 'https://www.kmplayer.com/home' }
if (-not $exe) {
  Add-Type -AssemblyName PresentationFramework
  $msg = "$($P.Name) не найден.`n`nОткрыть страницу загрузки?`n$($download[$player])`n`nЕсли плеер установлен в другую папку, укажите путь в $LA\LampaVLC\players.txt, например:`n$player=C:\путь\к\плееру.exe"
  if ([System.Windows.MessageBox]::Show($msg, 'Lampa -> плеер', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $download[$player] }
  exit 2
}
Start-Process -FilePath $exe -ArgumentList $line
