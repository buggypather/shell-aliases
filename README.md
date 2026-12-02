# Shell aliases

Short commands for the things you type all day: moving around, files and folders, network checks, git, npm, Python, Docker and Android's `adb`. One file per system, each with the same names where it makes sense (`gs` is `git status` everywhere), so your fingers don't have to switch.

| Folder | For | File | Shortcuts |
| --- | --- | --- | --- |
| [`win/`](win) | Windows, the classic `cmd.exe` prompt | `aliases.doskey` | about 250 |
| [`lnx/`](lnx) | Linux, bash or zsh | `aliases.sh` | about 215 |
| [`TMX/`](TMX) | Termux on Android | `aliases.sh` | about 165 |

Type `aliases` in any of them to see the list.

## Install

**Windows (cmd).** Download the `win` folder, and double-click `install-aliases.cmd`. It copies the list to `%USERPROFILE%\aliases.doskey` and sets cmd's AutoRun so every new window loads it. It uses your own account's setting, so no admin rights are needed, and it will not overwrite an AutoRun you already have (it prints the line to add instead). Open a new cmd window and type `aliases`.

**Linux.** From the `lnx` folder run `./install.sh`. It copies the file to `~/.config/shell-aliases/aliases.sh` and adds one `source` line to `~/.bashrc` (and `~/.zshrc` if you have one). Open a new terminal.

**Termux.** From the `TMX` folder run `bash install.sh`. For the phone shortcuts (`battery`, `say`, `notify`, `cpy`, `torch`...) also run `pkg install termux-api` and install the Termux:API app from the same place you got Termux (F-Droid or GitHub releases). Run `tsetup` once so `~/storage` exists.

Change anything: type `ea` to edit the file, `reload` to load your changes.

## Things to know

- **Windows:** these are doskey macros. They work only when typed at the prompt as the first word, not inside `.bat` files, after a pipe, or in PowerShell. In the file, `$*` means everything typed after the name, `$1`..`$9` single words, `$T` "then run", `$B` a pipe, `$G` `>`.
- **Names that hide real programs:** on Windows `ls`, `cat`, `cp`, `mv`, `rm` and `grep` hide the real ones if you have Git for Windows' tools on your PATH. Delete those lines if you want the real ones.
- **Risky ones are spelled out.** `rmrf` deletes without asking, `gpf` is `--force-with-lease`, and on Windows `rcm` mirrors a folder and deletes extra files at the destination (`rcdry` shows what it would do first). On Linux and Termux `rm`, `cp` and `mv` ask first.
- **Admin rights** are needed for `wifipw`, saving after `hosts`, and `netreset` on Windows.
- **Linux package names are the same everywhere:** `upd`, `pi`, `prm`, `pse` choose apt, dnf, pacman or zypper for you (Termux uses `pkg`).
- **Windows `ni`:** none of these use `ni` for npm install, so they don't clash with [antfu/ni](https://github.com/antfu/ni) or PowerShell's built-in `ni` (New-Item). `nin` is `npm install`.

## Termux backup and restore

`tbackup` saves all of Termux (home and installed programs) to `/sdcard/termux-backup-<date>.tar.gz`. To restore on a fresh Termux, run `tsetup`, then:

```sh
tar -zxf /sdcard/termux-backup-YYYYMMDD.tar.gz -C /data/data/com.termux/files --recursive-unlink --preserve-permissions
```

Then close and reopen Termux.

## Licence

MIT. See [LICENSE](LICENSE). Suggestions and pull requests are welcome.
