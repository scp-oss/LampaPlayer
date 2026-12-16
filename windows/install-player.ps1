# Lampa Player: скачать и поставить плеер с официального источника.
#   install-player.ps1 -Player mpv|vlc|mpc-hc|mpc-be|potplayer|kmplayer [-DryRun]
# mpv ставится без прав администратора в %LOCALAPPDATA%\Programs\mpv (portable-сборка shinchiro).
# Остальные — официальным установщиком (Windows спросит права администратора).
# Если скачать не вышло — открывается страница загрузки.
param([Parameter(Mandatory)][ValidateSet('mpv','vlc','mpc-hc','mpc-be','potplayer','kmplayer')][string]$Player, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072 } catch {}
$UA = 'LampaPlayer-Setup'   # Windows PowerShell 5.1 не даёт задать User-Agent через -Headers
$ProgressPreference = 'SilentlyContinue'   # иначе в 5.1 скачивание в разы медленнее
$log = Join-Path $env:LOCALAPPDATA 'LampaPlayer\install-player.log'
try { Start-Transcript -Path $log -Append | Out-Null } catch {}
$pages = @{ 'mpv' = 'https://github.com/shinchiro/mpv-winbuild-cmake/releases/latest'; 'vlc' = 'https://www.videolan.org/vlc/download-windows.html'
  'mpc-hc' = 'https://github.com/clsid2/mpc-hc/releases/latest'; 'mpc-be' = 'https://github.com/Aleksoid1978/MPC-BE/releases/latest'
  'potplayer' = 'https://potplayer.tv/'; 'kmplayer' = 'https://www.kmplayer.com/home' }
$tmp = Join-Path $env:TEMP ("lampaplayer-" + [guid]::NewGuid().ToString('N').Substring(0, 8))

function GhAsset($repo, $rx) {
  $r = Invoke-RestMethod -UseBasicParsing -UserAgent $UA "https://api.github.com/repos/$repo/releases/latest"
  $a = $r.assets | Where-Object { $_.name -match $rx } | Select-Object -First 1
  if (-not $a) { throw "в последнем релизе $repo нет файла $rx" }
  return $a.browser_download_url
}
function Get-File($url, $name) {
  $f = Join-Path $tmp $name
  if ($DryRun) { Write-Output "DOWNLOAD $url"; return $f }
  New-Item -ItemType Directory -Force $tmp | Out-Null
  Invoke-WebRequest -UseBasicParsing -UserAgent $UA $url -OutFile $f
  return $f
}
function Run($exe, $args2) {
  if ($DryRun) { Write-Output "RUN $exe $args2"; return }
  $p = Start-Process -FilePath $exe -ArgumentList $args2 -Verb RunAs -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "установщик вернул код $($p.ExitCode)" }
}

try {
  switch ($Player) {
    'mpv' {
      # обычная сборка x86_64 (не -v3: та требует AVX2)
      $url = GhAsset 'shinchiro/mpv-winbuild-cmake' '^mpv-x86_64-\d{8}-git-[0-9a-f]+\.7z$'
      $arc = Get-File $url 'mpv.7z'
      $z = Get-File 'https://www.7-zip.org/a/7zr.exe' '7zr.exe'
      $dst = Join-Path $env:LOCALAPPDATA 'Programs\mpv'
      if ($DryRun) { Write-Output "EXTRACT -> $dst"; break }
      New-Item -ItemType Directory -Force $dst | Out-Null
      $p = Start-Process -FilePath $z -ArgumentList @('x', '-y', "-o`"$dst`"", "`"$arc`"") -Wait -PassThru -WindowStyle Hidden
      if ($p.ExitCode -ne 0 -or -not (Test-Path (Join-Path $dst 'mpv.exe'))) { throw "не удалось распаковать mpv" }
      # настройки HDR: на HDR-мониторе (HDR включён в Windows) — HDR как есть, на обычном — аккуратное сжатие яркости.
      # Свой mpv.conf не трогаем.
      $pc = Join-Path $dst 'portable_config'; New-Item -ItemType Directory -Force $pc | Out-Null
      $conf = Join-Path $pc 'mpv.conf'
      if (-not (Test-Path $conf)) {
        $lines = @(
          '# Lampa Player: mpv с HDR',
          '# Рендер libplacebo (gpu-next) через Direct3D 11 и аппаратное декодирование',
          'vo=gpu-next',
          'gpu-api=d3d11',
          'hwdec=auto-safe',
          '# HDR-монитор и HDR включён в Windows (Параметры > Дисплей > HDR): видео выводится в HDR',
          'target-colorspace-hint=yes',
          '# обычный (SDR) монитор: тонмаппинг HDR -> SDR с анализом яркости кадра',
          'tone-mapping=auto',
          'hdr-compute-peak=yes',
          '# качество масштабирования',
          'profile=high-quality',
          '# русская дорожка и субтитры в приоритете',
          'alang=ru,rus,en,eng',
          'slang=ru,rus'
        )
        [IO.File]::WriteAllLines($conf, $lines, (New-Object Text.UTF8Encoding($false)))
      }
      Set-Content -Path (Join-Path $dst '.lampaplayer') -Value 'installed by LampaPlayer-Setup' -Encoding ASCII
      # чтобы находился через App Paths
      $k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\mpv.exe'
      New-Item -Force $k | Out-Null; Set-ItemProperty $k '(default)' (Join-Path $dst 'mpv.exe')
    }
    'vlc' {
      $html = (Invoke-WebRequest -UseBasicParsing -UserAgent $UA 'https://get.videolan.org/vlc/last/win64/').Content
      $name = [regex]::Matches($html, 'vlc-[\d.]+-win64\.exe(?=")') | Select-Object -First 1
      if (-not $name) { throw "не найден установщик VLC" }
      Run (Get-File "https://get.videolan.org/vlc/last/win64/$($name.Value)" 'vlc-setup.exe') '/S'
    }
    'mpc-hc' { Run (Get-File (GhAsset 'clsid2/mpc-hc' '^MPC-HC\.[\d.]+\.x64\.exe$') 'mpc-hc-setup.exe') '/VERYSILENT /NORESTART /SP-' }
    'mpc-be' {
      $zip = Get-File (GhAsset 'Aleksoid1978/MPC-BE' '^MPC-BE\.[\d.]+\.x64-installer\.zip$') 'mpc-be.zip'
      if ($DryRun) { Run 'mpc-be-installer.exe' '/VERYSILENT /NORESTART /SP-'; break }
      Expand-Archive -Force $zip (Join-Path $tmp 'mpc-be')
      $exe = Get-ChildItem (Join-Path $tmp 'mpc-be') -Filter '*.exe' -Recurse | Select-Object -First 1
      Run $exe.FullName '/VERYSILENT /NORESTART /SP-'
    }
    'potplayer' { Run (Get-File 'https://t1.daumcdn.net/potplayer/PotPlayer/Version/Latest/PotPlayerSetup64.exe' 'potplayer-setup.exe') '/S' }
    'kmplayer' { throw "у KMPlayer нет постоянной ссылки на установщик" }
  }
  Write-Output "OK $Player"
  $rc = 0
} catch {
  Write-Output "FAIL $Player : $($_.Exception.Message)"
  if (-not $DryRun) { Start-Process $pages[$Player] }
  $rc = 1
} finally {
  if (-not $DryRun -and (Test-Path $tmp)) { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
}
# exit внутри try под Start-Transcript в 5.1 даёт «Системная ошибка» — выходим после finally
try { Stop-Transcript | Out-Null } catch {}
exit $rc
