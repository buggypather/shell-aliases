# Shell aliases

Short commands for the things you type all day: moving around, files and folders, network checks, git, npm, Python, Docker and Android's `adb`. One file per system, each with the same names where it makes sense (`gs` is `git status` everywhere), so your fingers don't have to switch.

| Folder | For | File | Shortcuts |
| --- | --- | --- | --- |
| [`win/`](win) | Windows, the classic `cmd.exe` prompt | `aliases.doskey` | about 250 |
| [`pwr/`](pwr) | Windows, PowerShell (5.1 and 7) | `aliases.ps1` | about 230 |
| [`lnx/`](lnx) | Linux, bash or zsh | `aliases.sh` | about 215 |
| [`TMX/`](TMX) | Termux on Android | `aliases.sh` | about 165 |

Type `aliases` in any of them to see the list.

## Install

**Windows (cmd).** Download the `win` folder, and double-click `install-aliases.cmd`. It copies the list to `%USERPROFILE%\aliases.doskey` and sets cmd's AutoRun so every new window loads it. It uses your own account's setting, so no admin rights are needed, and it will not overwrite an AutoRun you already have (it prints the line to add instead). Open a new cmd window and type `aliases`.

**Linux.** From the `lnx` folder run `./install.sh`. It copies the file to `~/.config/shell-aliases/aliases.sh` and adds one `source` line to `~/.bashrc` (and `~/.zshrc` if you have one). Open a new terminal.

**Termux.** From the `TMX` folder run `bash install.sh`. For the phone shortcuts (`battery`, `say`, `notify`, `cpy`, `torch`...) also run `pkg install termux-api` and install the Termux:API app from the same place you got Termux (F-Droid or GitHub releases). Run `tsetup` once so `~/storage` exists.

**Windows (PowerShell).** Use this instead of, or as well as, the cmd version; the two use the same names. Open PowerShell in the `pwr` folder and run these three lines:

```powershell
Copy-Item aliases.ps1 $HOME\aliases.ps1
if (-not (Test-Path $PROFILE.CurrentUserAllHosts)) { New-Item -Force $PROFILE.CurrentUserAllHosts | Out-Null }
Add-Content $PROFILE.CurrentUserAllHosts '. $HOME\aliases.ps1'
```

That adds one line to your PowerShell profile and leaves anything already in it alone. Windows blocks profiles by default, so if you see "running scripts is disabled", run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once (no admin needed) and open a new window. Windows PowerShell 5.1 and PowerShell 7 have separate profiles, so run the three lines in each one you use.

Change anything: type `ea` to edit the file. In cmd, Linux and Termux type `reload` to load your changes; in PowerShell type `. $HOME\aliases.ps1` (dot, space, path).

## Warnings for Windows Users

- **Windows:** these are doskey macros. They work only when typed at the prompt as the first word, not inside `.bat` files, after a pipe, or in PowerShell. In the file, `$*` means everything typed after the name, `$1`..`$9` single words, `$T` "then run", `$B` a pipe, `$G` `>`.
- **Names that hide real programs:** on Windows `ls`, `cat`, `cp`, `mv`, `rm` and `grep` hide the real ones if you have Git for Windows' tools on your PATH. Delete those lines if you want the real ones.
- **Risky ones are spelled out.** `rmrf` deletes without asking, `gpf` is `--force-with-lease`, and on Windows `rcm` mirrors a folder and deletes extra files at the destination (`rcdry` shows what it would do first). On Linux and Termux `rm`, `cp` and `mv` ask first.
- **PowerShell:** these are functions, so they take extra words (`gc fix the bug` runs `git commit -m "fix the bug"`). They are in the file, not a module, so nothing else on your PC is touched. `gc`, `gl`, `gm` and `gp` replace PowerShell's own short names for Get-Content, Get-Location, Get-Member and Get-ItemProperty in your window only; scripts and other windows keep the originals. Use `scoop` shortcuts `sci`, `scu`, `scs`, `scl` (not `si`/`sl`), and `killn` to close a program by name.

## Warnings for Linux Users

- **Linux package names are the same everywhere:** `upd`, `pi`, `prm`, `pse` choose apt, dnf, pacman or zypper for you (Termux uses `pkg`).

## Dangerous PowerShell shortcuts

Some of these cannot be undone. In `aliases.ps1` each is marked `IRREVERSIBLE`, and the ones below stop and ask you to type `y` first. There is no Recycle Bin and no Undo for any of them.

| Shortcut | What it does | Why it is dangerous |
| --- | --- | --- |
| `rmrf folder` | Deletes a folder and everything inside it | Skips the Recycle Bin. Gone for good. |
| `rmf file...` | Deletes files | Skips the Recycle Bin. Gone for good. |
| `rcm from to` | Makes `to` an exact copy of `from` | Deletes everything in `to` that is not in `from`. Swap the two by mistake and you wipe the folder you meant to keep. Run `rcdry from to` first to see what would happen. |
| `gcleanf` | Deletes every untracked file in the git repo | Files git has never saved cannot be brought back. |
| `gnuke` | Throws away all uncommitted changes | Your unsaved edits to tracked files are lost. |
| `gpf` | Force-pushes your branch | Rewrites history on the server. Teammates who pulled the old history will have trouble. (Does not ask.) |
| `killn name`, `killpid id` | Force-closes a program | It does not get to save. |
| `reboot`, `shut` | Restarts or shuts down at once | Programs do not get to save. |
| `wslx` | Stops every WSL distro | Anything running inside them ends. |
| `netreset` | Resets Winsock and IP settings | Can erase static IP addresses and some VPN or adapter settings. Needs a restart. |
| `nrm`, `nfresh` | Delete `node_modules` | Safe, but reinstalling takes a while and needs the internet. (Do not ask.) |

Try `rcdry`, `gclean` (a preview of `gcleanf`) and `gs` before the real thing. The cmd (doskey) versions of `rmrf`, `rmf`, `rcm` and `reboot` do **not** ask first, so take the same care there.
- **Admin rights** are needed for `wifipw`, saving after `hosts`, and `netreset` on Windows.
- **Windows `ni`:** none of these use `ni` for npm install, so they don't clash with [antfu/ni](https://github.com/antfu/ni) or PowerShell's built-in `ni` (New-Item). `nin` is `npm install`.

## Termux backup and restore

`tbackup` saves all of Termux (home and installed programs) to `/sdcard/termux-backup-<date>.tar.gz`. To restore on a fresh Termux, run `tsetup`, then:

```sh
tar -zxf /sdcard/termux-backup-YYYYMMDD.tar.gz -C /data/data/com.termux/files --recursive-unlink --preserve-permissions
```

Then close and reopen Termux.

## Licence

MIT. See [LICENSE](LICENSE). Suggestions and pull requests are welcome.
