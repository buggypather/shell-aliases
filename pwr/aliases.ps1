# aliases.ps1 - short commands for PowerShell (Windows PowerShell 5.1 and PowerShell 7)
#
# Same names as win/aliases.doskey where it makes sense, so `gs` is `git status`
# in both. Type `aliases` to list them and `ea` to edit this file.
#
# These are functions, so they take extra words: `gc fix the bug` runs
# git commit -m "fix the bug", and `gco main` runs git checkout main.
#
# DANGER: a few of these cannot be undone. Each one is marked "IRREVERSIBLE"
# below, and the ones that delete or stop things ask you to type y first.

# ---- make room: PowerShell's own short names win over functions, so drop the ones we replace ----
# (gc = Get-Content, gl = Get-Location, gm = Get-Member, gp = Get-ItemProperty)
# Only this window is changed. Scripts and other windows keep the originals.
foreach ($n in 'gc', 'gl', 'gm', 'gp') {
    Remove-Item -Path "Alias:\$n" -Force -ErrorAction SilentlyContinue
}

# ask y/N before something that cannot be undone
function Confirm-Danger([string]$what) {
    $a = Read-Host "$what  Type y to go ahead"
    return ($a -eq 'y' -or $a -eq 'Y')
}

# ---- this file ----
# To load changes in the window you have open, type:  . $HOME\aliases.ps1   (dot, space, path)
$global:ShellAliasesFile = $PSCommandPath
function aliases { (Get-ChildItem Function:\ | Where-Object { $_.ScriptBlock.File -eq $global:ShellAliasesFile } | Sort-Object Name | ForEach-Object { $_.Name }) -join '  ' }
function ea { notepad $global:ShellAliasesFile }

# ---- moving around ----
function .. { Set-Location .. }
function ... { Set-Location ..\.. }
function .... { Set-Location ..\..\.. }
function ~ { Set-Location $HOME }
function desk { Set-Location "$HOME\Desktop" }
function docs { Set-Location "$HOME\Documents" }
function dl { Set-Location "$HOME\Downloads" }
function appdata { Set-Location $env:APPDATA }
function temp { Set-Location $env:TEMP }
function mkcd([string]$d) { New-Item -ItemType Directory -Force -Path $d | Out-Null; Set-Location $d }
function e. { explorer . }
function open { Start-Process @args }
function c { Clear-Host }
function x { exit }

# ---- files and folders ----
function la { Get-ChildItem -Force @args }
function ll { Get-ChildItem @args | Format-Table Mode, LastWriteTime, Length, Name -AutoSize }
function lt { Get-ChildItem @args | Sort-Object LastWriteTime -Descending }
function dirs { Get-ChildItem -Directory @args | Select-Object -ExpandProperty Name }
function files { Get-ChildItem -File @args | Select-Object -ExpandProperty Name }
function treef { tree.com /f @args }
function mkd { New-Item -ItemType Directory -Force @args }
function touch([string]$f) { if (Test-Path $f) { (Get-Item $f).LastWriteTime = Get-Date } else { New-Item -ItemType File $f | Out-Null } }
function cpr { Copy-Item -Recurse -Force @args }
function which { Get-Command @args | Select-Object Name, CommandType, Source }
function ff([string]$p) { Get-ChildItem -Recurse -File -Filter "*$p*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName }
function grr([string]$p) { Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue | Select-String -Pattern $p }
function count { @(Get-ChildItem @args).Count }
function sizes { Get-ChildItem @args | Sort-Object Length -Descending | Select-Object -First 20 Name, @{ n = 'MB'; e = { [math]::Round($_.Length / 1MB, 2) } } }
function hash([string]$f) { Get-FileHash -Algorithm SHA256 $f }
function md5([string]$f) { Get-FileHash -Algorithm MD5 $f }
function sha1([string]$f) { Get-FileHash -Algorithm SHA1 $f }
function edit { notepad @args }
function paths { $env:PATH -split ';' }
function zipit { Compress-Archive -Path $args[1..($args.Count - 1)] -DestinationPath "$($args[0]).zip" }
function unzip([string]$z, [string]$to = '.') { Expand-Archive -Path $z -DestinationPath $to }

# IRREVERSIBLE: no Recycle Bin. Deletes the folder and everything inside it for good.
function rmrf([string]$p) {
    if (-not (Test-Path $p)) { Write-Host "Not found: $p"; return }
    $n = @(Get-ChildItem -Recurse -Force $p -ErrorAction SilentlyContinue).Count
    if (Confirm-Danger "PERMANENTLY delete '$p' and $n item(s) inside it, with no Recycle Bin?") {
        Remove-Item -Recurse -Force $p
    }
    else { Write-Host 'Cancelled.' }
}
# IRREVERSIBLE: no Recycle Bin. Deletes files for good, no questions asked about each one.
function rmf { if (Confirm-Danger "PERMANENTLY delete: $($args -join ', ')?") { Remove-Item -Force @args } else { Write-Host 'Cancelled.' } }

# ---- processes ----
function psg([string]$n) { Get-Process | Where-Object { $_.ProcessName -like "*$n*" } }
# IRREVERSIBLE: stops the program at once. Anything it had not saved is lost.
# (kill itself is left alone: PowerShell already has it.)
function killn([string]$n) { if (Confirm-Danger "Force-close every '$n'? Unsaved work in it is lost.") { Stop-Process -Name $n -Force } else { Write-Host 'Cancelled.' } }
function killpid([int]$p) { if (Confirm-Danger "Force-close process $p? Unsaved work in it is lost.") { Stop-Process -Id $p -Force } else { Write-Host 'Cancelled.' } }

# ---- network ----
function ipa { ipconfig /all }
function flushdns { ipconfig /flushdns }
function renew { ipconfig /release; ipconfig /renew }
function dnscache { Get-DnsClientCache }
function myip { (Invoke-RestMethod https://api.ipify.org) }
function online { Test-Connection 1.1.1.1 -Count 2 }
function ping4 { ping.exe -4 @args }
function pingt { ping.exe -t @args }
function trace { tracert @args }
function nsl { Resolve-DnsName @args }
function ports { netstat -ano }
function listen { netstat -ano | Select-String LISTENING }
function port([string]$p) { netstat -ano | Select-String ":$p" }
function conns { netstat -ano | Select-String ESTABLISHED }
function tport([string]$h, [int]$p) { Test-NetConnection $h -Port $p }
function wifi { netsh wlan show interfaces }
function wifis { netsh wlan show profiles }
function wifiscan { netsh wlan show networks mode=bssid }
# Shows a saved Wi-Fi password on screen. Needs an Administrator window.
function wifipw([string]$n) { netsh wlan show profile name="$n" key=clear }
function fw { netsh advfirewall show allprofiles }
function hosts { Start-Process notepad "$env:SystemRoot\System32\drivers\etc\hosts" -Verb RunAs }
function headers { curl.exe -sI @args }
function get { curl.exe -L -O @args }
function serve { python -m http.server @args }
function weather([string]$city = '') { curl.exe -s "wttr.in/${city}?0" }
function sshpub { Get-Content "$HOME\.ssh\id_ed25519.pub" | Set-Clipboard; Write-Host 'Public key copied.' }
function sshk([string]$mail) { ssh-keygen -t ed25519 -C "$mail" }
# IRREVERSIBLE: resets Windows network settings (Winsock and IP). Saved static IPs and some VPN or
# adapter settings may be lost. Needs Administrator and a restart.
function netreset {
    if (Confirm-Danger 'Reset Winsock and IP settings? Static IPs and some VPN settings may be lost.') {
        netsh winsock reset; netsh int ip reset
    }
    else { Write-Host 'Cancelled.' }
}

# ---- system ----
function sysinfo { systeminfo }
function uptime { (Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime }
function df { Get-PSDrive -PSProvider FileSystem }
function me { whoami /all }
function envedit { rundll32 sysdm.cpl, EditEnvironmentVariables }
function services { services.msc }
function devmgr { devmgmt.msc }
function diskmgr { diskmgmt.msc }
function programs { appwiz.cpl }
function adapters { ncpa.cpl }
function startup { explorer shell:startup }
function svc([string]$n) { Get-Service $n }
function svcstart([string]$n) { Start-Service $n }
function svcstop([string]$n) { Stop-Service $n }
function tasks { Get-ScheduledTask | Where-Object State -ne Disabled | Select-Object TaskName, State }
function fixsys { sfc /scannow }
function checkimg { DISM /Online /Cleanup-Image /CheckHealth }
function fiximg { DISM /Online /Cleanup-Image /RestoreHealth }
function gpupd { gpupdate /force }
function lock { rundll32 user32.dll, LockWorkStation }
function paste { Get-Clipboard }
function copyfile([string]$f) { Get-Content $f -Raw | Set-Clipboard }
function cpd { (Get-Location).Path | Set-Clipboard }
# IRREVERSIBLE: these act at once. Windows does not wait for you to save your work.
function reboot { if (Confirm-Danger 'Restart NOW? Unsaved work in open programs is lost.') { shutdown /r /t 0 } else { Write-Host 'Cancelled.' } }
function shut { if (Confirm-Danger 'Shut down NOW? Unsaved work in open programs is lost.') { shutdown /s /t 0 } else { Write-Host 'Cancelled.' } }
function shutin([int]$sec) { shutdown /s /t $sec; Write-Host 'Type shutcancel to stop it.' }
function shutcancel { shutdown /a }
function wslx { if (Confirm-Danger 'Stop ALL WSL distros? Anything running inside them ends.') { wsl --shutdown } else { Write-Host 'Cancelled.' } }

# ---- copying big folders (robocopy) ----
function rcc([string]$from, [string]$to) { robocopy $from $to /E /R:1 /W:1 /NP }
function rcmt([string]$from, [string]$to) { robocopy $from $to /E /MT:16 /R:1 /W:1 /NP }
# Shows what rcm would do without changing anything. Run this first.
function rcdry([string]$from, [string]$to) { robocopy $from $to /MIR /L /NP }
# IRREVERSIBLE: makes the destination an exact copy of the source, which DELETES files that are
# only in the destination. Swap the two folders by mistake and you wipe the one you meant to keep.
function rcm([string]$from, [string]$to) {
    rcdry $from $to
    if (Confirm-Danger "Mirror '$from' onto '$to'? Anything only in '$to' is deleted for good.") {
        robocopy $from $to /MIR /R:1 /W:1 /NP
    }
    else { Write-Host 'Cancelled.' }
}

# ---- git ----
function g { git @args }
function gs { git status -sb }
function ga { git add @args }
function gaa { git add -A }
function gc { git commit -m ($args -join ' ') }
function gca { git commit -a -m ($args -join ' ') }
function gamend { git commit --amend --no-edit }
function gwip { git add -A; git commit -m 'wip' }
function gundo { git reset --soft HEAD~1 }
function gp { git push }
function gpu { git push -u origin HEAD }
# Overwrites the remote branch with yours, but only if nobody else pushed since you last fetched.
# Safer than --force, still rewrites history others may have pulled.
function gpf { git push --force-with-lease }
function gpl { git pull }
function gplr { git pull --rebase }
function gf { git fetch --all --prune }
function gco { git checkout @args }
function gcb { git checkout -b @args }
function gsw { git switch @args }
function gswc { git switch -c @args }
function gmain { git switch main; git pull }
function gb { git branch @args }
function gba { git branch -a }
function gbd { git branch -d @args }
function gbr { git branch --show-current }
function gbv { git branch -vv }
function gd { git diff @args }
function gds { git diff --staged }
function gl { git log --oneline --graph --decorate -20 }
function gla { git log --oneline --graph --decorate --all }
function gsh { git show @args }
function gbl { git blame @args }
function gst { git stash }
function gstp { git stash pop }
function gstl { git stash list }
function grs { git restore @args }
function grss { git restore --staged @args }
function gm { git merge @args }
function grb { git rebase @args }
function grbc { git rebase --continue }
function gcp { git cherry-pick @args }
function gcl { git clone @args }
function gr { git remote -v }
function gt { git tag @args }
function gwho { git shortlog -sn }
function gchanged { git diff --name-only }
function gcount { git rev-list --count HEAD }
function gsub { git submodule update --init --recursive }
# Lists what "git clean" would delete (untracked files). Deletes nothing. Run gcleanf to do it.
function gclean { git clean -fdn }
# IRREVERSIBLE: deletes every untracked file and folder in this repo. Not in the Recycle Bin.
function gcleanf { git clean -fdn; if (Confirm-Danger 'Delete all the files listed above for good?') { git clean -fd } else { Write-Host 'Cancelled.' } }
# IRREVERSIBLE: throws away every uncommitted change in tracked files.
function gnuke { git status -sb; if (Confirm-Danger 'Throw away ALL uncommitted changes to tracked files?') { git reset --hard } else { Write-Host 'Cancelled.' } }

# ---- github cli ----
function ghpr { gh pr create --fill }
function ghprl { gh pr list }
function ghco { gh pr checkout @args }
function ghweb { gh repo view --web }
function ghrun { gh run list -L 5 }
function ghwatch { gh run watch }

# ---- npm ----
function n { npm @args }
function nx { npx @args }
function ninit { npm init -y }
function nv { node -v; npm -v }
function nin { npm install @args }
function nid { npm install -D @args }
function nig { npm install -g @args }
function nun { npm uninstall @args }
function nci { npm ci }
function nr { npm run @args }
function nst { npm start }
function nt { npm test }
function nb { npm run build }
function nd { npm run dev }
function nrl { npm run lint }
function nout { npm outdated }
function nup { npm update }
function nls { npm ls --depth=0 }
function nlsg { npm ls -g --depth=0 }
function naudit { npm audit }
function nauditfix { npm audit fix }
function nview { npm view @args }
function nwhy { npm explain @args }
function nprune { npm prune }
function ncache { npm cache verify }
function nconfig { npm config list }
function nroot { npm root -g }
# Deletes node_modules (npm install brings it back, but it can take minutes and needs the internet).
function nrm { if (Test-Path node_modules) { Remove-Item -Recurse -Force node_modules } else { Write-Host 'No node_modules here.' } }
function nfresh { nrm; npm install }

# ---- installing programs ----
function wi { winget install @args }
function wu { winget upgrade @args }
function wua { winget upgrade --all }
function ws { winget search @args }
function wsh { winget show @args }
function wl { winget list @args }
function wrm { winget uninstall @args }
# scoop (named sc* because PowerShell already uses si and sl for something else)
function sci { scoop install @args }
function scu { scoop update * }
function scs { scoop search @args }
function scl { scoop list }

# ---- python ----
function pyv { python --version }
function venv { python -m venv .venv }
function va { .\.venv\Scripts\Activate.ps1 }
function vd { deactivate }
function pipi { python -m pip install @args }
function pipu { python -m pip install --upgrade @args }
function pipl { python -m pip list }
function pipf { python -m pip freeze | Out-File -Encoding ascii requirements.txt }
function pipr { python -m pip install -r requirements.txt }

# ---- android (adb) ----
function adbd { adb devices }
function adbi { adb install -r @args }
function adbu { adb uninstall @args }
function adbs { adb shell @args }
function adbl { adb logcat @args }
function adbcl { adb logcat -c }
function adbp { adb push @args }
function adbpl { adb pull @args }
function adbpk([string]$n) { adb shell pm list packages | Select-String $n }
function adbshot { adb shell screencap -p /sdcard/screen.png; adb pull /sdcard/screen.png screen.png }
function adbr { adb reboot }
function adbw { adb tcpip 5555 }
function adbc { adb connect @args }
function adbk { adb kill-server; adb start-server }

# ---- docker and wsl ----
function d { docker @args }
function dps { docker ps @args }
function dpa { docker ps -a }
function di { docker images }
function dex { docker exec -it @args }
function dcu { docker compose up -d }
function dcd { docker compose down }
function dcl { docker compose logs -f @args }
function dprune { docker system prune }
function wsls { wsl -l -v }
function ubu { wsl -d Ubuntu }
