# shell-aliases / lnx / aliases.sh
# Aliases and small functions for bash and zsh on Linux (Debian/Ubuntu, Fedora, Arch and friends).
# Install: run ./install.sh, or add this line to ~/.bashrc (or ~/.zshrc):  source /path/to/aliases.sh
# Type `aliases` to see what is defined. Anything risky has a long name or asks first.

# Only for interactive shells.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac

# ---- helpers (used below) ----
_have() { command -v "$1" >/dev/null 2>&1; }

# ---- this file ----
alias aliases='alias | sort | less'
alias ea='${EDITOR:-nano} "${ALIASES_FILE:-$HOME/.config/shell-aliases/aliases.sh}"'
alias reload='source "${ALIASES_FILE:-$HOME/.config/shell-aliases/aliases.sh}"'
alias h='history | tail -50'
alias hg='history | grep -i'

# ---- moving around ----
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias ~='cd ~'
alias desk='cd ~/Desktop'
alias docs='cd ~/Documents'
alias dl='cd ~/Downloads'
alias c='clear'
alias q='exit'
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
up() { # up 3  -> cd ../../..
  local n=${1:-1} p=""
  while [ "$n" -gt 0 ]; do p="../$p"; n=$((n-1)); done
  cd "${p:-.}" || return
}

# ---- listing ----
if ls --color=auto >/dev/null 2>&1; then alias ls='ls --color=auto -v'; fi
alias ll='ls -lh'
alias la='ls -lAh'
alias lt='ls -lAht'          # newest first
alias lS='ls -lAhS'          # biggest first
alias lsd='ls -d */ 2>/dev/null'
alias l1='ls -1'
alias tree2='tree -L 2'

# ---- safety nets: ask before overwriting or removing ----
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -I --preserve-root'
alias ln='ln -i'
alias mkdir='mkdir -pv'
alias chown='chown --preserve-root'
alias chmod='chmod --preserve-root'
alias rmrf='rm -rf'          # no questions asked: spell it out on purpose

# ---- reading and searching ----
alias grep='grep --color=auto'
alias egrep='grep -E --color=auto'
alias less='less -R'
alias gril='grep -ril'                       # gril text  -> files containing it
ff() { find . -iname "*$1*" 2>/dev/null; }   # find a file by part of its name
alias count='ls -1 | wc -l'
alias path='echo "$PATH" | tr ":" "\n"'
alias now='date "+%Y-%m-%d %H:%M:%S"'
alias week='date +%V'
alias cls='clear'

# ---- disk and files ----
alias df='df -h'
alias du='du -h'
alias du1='du -h --max-depth=1 | sort -h'
alias biggest='du -ah . 2>/dev/null | sort -rh | head -20'
alias free='free -h'
alias mounts='mount | column -t'
alias lsblk2='lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,LABEL'
alias sha='sha256sum'
alias md5='md5sum'
alias cpv='rsync -ah --progress'             # cpv src dest  (copy with a progress bar)
alias mvv='rsync -ah --progress --remove-source-files'
# bak file...  -> file.bak.<date-time>
bak() { for f in "$@"; do cp -ai -- "$f" "$f.bak.$(date +%Y%m%d-%H%M%S)"; done; }

extract() { # extract any common archive
  [ -f "$1" ] || { echo "extract: '$1' is not a file" >&2; return 1; }
  case "$1" in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.xz|*.txz)   tar xJf "$1" ;;
    *.tar.zst)        tar --zstd -xf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.zip|*.apk|*.jar) unzip "$1" ;;
    *.7z)             7z x "$1" ;;
    *.rar)            unrar x "$1" 2>/dev/null || 7z x "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.xz)             unxz "$1" ;;
    *) echo "extract: don't know how to unpack '$1'" >&2; return 1 ;;
  esac
}
alias x='extract'
targz() { tar czf "${1%/}.tar.gz" "${1%/}"; }   # targz folder -> folder.tar.gz
alias zipit='zip -r'

# ---- processes ----
psg() { ps aux | grep -i "[${1:0:1}]${1:1}"; }   # psg name  (the brackets keep grep out of its own result)
alias top10='ps aux --sort=-%mem | head -11'
alias cpu10='ps aux --sort=-%cpu | head -11'
alias jobs='jobs -l'
alias killn='pkill -f'                       # killn part-of-name

# ---- network ----
alias ports='ss -tulpn'
alias listen='ss -tlnp'
alias conns='ss -tn state established'
alias ping='ping -c 5'
alias pingt='ping -c 1000'
alias myip='curl -s https://api.ipify.org; echo'
alias ipa='ip -br -c addr'
alias iplink='ip -br -c link'
alias headers='curl -sI'
alias get='curl -LO'
alias serve='python3 -m http.server'
alias wifi='nmcli device wifi list'
alias wifiup='nmcli radio wifi on'
alias wifidown='nmcli radio wifi off'
alias flushdns='resolvectl flush-caches'
alias dnsget='dig +short'
alias trace='traceroute'
alias speed='curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple'
port() { ss -tulpn | grep -i ":${1:?port number}\b"; }   # port 3000  -> who is using it
weather() { curl -s "wttr.in/${1:-}?0"; }

# ---- system ----
alias sysinfo='uname -a; echo; lscpu | head -15; echo; free -h'
alias ver='cat /etc/os-release'
alias rebootnow='sudo systemctl reboot'
alias poweroffnow='sudo systemctl poweroff'
alias svc='systemctl status'
alias svcstart='sudo systemctl start'
alias svcstop='sudo systemctl stop'
alias svcre='sudo systemctl restart'
alias svcl='systemctl list-units --type=service --state=running'
alias logs='journalctl -xe'
alias logf='journalctl -f'
alias bootlog='journalctl -b -p err'
alias temps='sensors'
alias please='sudo $(fc -ln -1)'             # run the last command again with sudo
alias sudo='sudo '                           # lets aliases work after sudo

# ---- packages: one set of names whatever the distribution ----
if _have apt; then
  alias upd='sudo apt update && sudo apt upgrade'
  alias pi='sudo apt install'
  alias prm='sudo apt remove'
  alias pse='apt search'
  alias psh='apt show'
  alias pclean='sudo apt autoremove && sudo apt autoclean'
elif _have dnf; then
  alias upd='sudo dnf upgrade --refresh'
  alias pi='sudo dnf install'
  alias prm='sudo dnf remove'
  alias pse='dnf search'
  alias psh='dnf info'
  alias pclean='sudo dnf autoremove'
elif _have pacman; then
  alias upd='sudo pacman -Syu'
  alias pi='sudo pacman -S'
  alias prm='sudo pacman -Rns'
  alias pse='pacman -Ss'
  alias psh='pacman -Si'
  alias pclean='sudo pacman -Sc'
elif _have zypper; then
  alias upd='sudo zypper refresh && sudo zypper update'
  alias pi='sudo zypper install'
  alias prm='sudo zypper remove'
  alias pse='zypper search'
  alias psh='zypper info'
fi
alias fpu='flatpak update'

# ---- clipboard (X11, Wayland or macOS-style names) ----
if _have wl-copy; then
  alias cpy='wl-copy'; alias pst='wl-paste'
elif _have xclip; then
  alias cpy='xclip -selection clipboard'; alias pst='xclip -selection clipboard -o'
fi
alias cpd='pwd | tr -d "\n" | cpy'           # copy the current folder's path
alias sshpub='cat ~/.ssh/id_ed25519.pub | cpy'
alias sshk='ssh-keygen -t ed25519 -C'
alias scpr='scp -r'

# ---- git ----
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
gc() { git commit -m "$*"; }                 # gc fix the thing   (no quotes needed)
gca() { git commit -a -m "$*"; }
alias gamend='git commit --amend --no-edit'
alias gwip='git add -A && git commit -m "wip"'
alias gundo='git reset --soft HEAD~1'
alias gp='git push'
alias gpu='git push -u origin HEAD'
alias gpf='git push --force-with-lease'
alias gpl='git pull'
alias gplr='git pull --rebase'
alias gf='git fetch --all --prune'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gswc='git switch -c'
alias gmain='git switch main && git pull'
alias gb='git branch'
alias gba='git branch -a'
alias gbd='git branch -d'
alias gbr='git branch --show-current'
alias gbv='git branch -vv'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all'
alias glo='git log --oneline -n'
alias gsh='git show'
alias gbl='git blame'
alias gst='git stash'
alias gstp='git stash pop'
alias gstl='git stash list'
alias grs='git restore'
alias grss='git restore --staged'
alias gm='git merge'
alias grb='git rebase'
alias grbc='git rebase --continue'
alias gcp='git cherry-pick'
alias gcl='git clone'
alias gr='git remote -v'
alias gt='git tag'
alias gclean='git clean -fdn'               # a dry run: shows what would go
alias gwho='git shortlog -sn'
alias gchanged='git diff --name-only'
alias gcount='git rev-list --count HEAD'
alias gsub='git submodule update --init --recursive'
alias groot='cd "$(git rev-parse --show-toplevel)"'

# ---- GitHub CLI ----
alias ghpr='gh pr create --fill'
alias ghprl='gh pr list'
alias ghco='gh pr checkout'
alias ghweb='gh repo view --web'
alias ghrun='gh run list -L 5'
alias ghwatch='gh run watch'

# ---- npm ----
alias n='npm'
alias nx='npx'
alias ninit='npm init -y'
alias nv='node -v; npm -v'
alias nin='npm install'
alias nid='npm install -D'
alias nig='npm install -g'
alias nun='npm uninstall'
alias nci='npm ci'
alias nr='npm run'
alias nst='npm start'
alias nt='npm test'
alias nb='npm run build'
alias nd='npm run dev'
alias nrl='npm run lint'
alias nout='npm outdated'
alias nup='npm update'
alias nls='npm ls --depth=0'
alias nlsg='npm ls -g --depth=0'
alias naudit='npm audit'
alias nauditfix='npm audit fix'
alias nview='npm view'
alias nwhy='npm explain'
alias nprune='npm prune'
alias ncache='npm cache verify'
alias nroot='npm root -g'
alias nrm='rm -rf node_modules'
alias nfresh='rm -rf node_modules && npm install'

# ---- Python ----
alias py='python3'
alias pyv='python3 --version'
alias venv='python3 -m venv .venv'
alias va='source .venv/bin/activate'
alias vd='deactivate'
alias pipi='python3 -m pip install'
alias pipu='python3 -m pip install --upgrade'
alias pipl='python3 -m pip list'
alias pipf='python3 -m pip freeze > requirements.txt'
alias pipr='python3 -m pip install -r requirements.txt'

# ---- Docker ----
alias d='docker'
alias dps='docker ps'
alias dpa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'
alias dprune='docker system prune'

# ---- Android phone over USB (adb) ----
alias adbd='adb devices'
alias adbi='adb install -r'
alias adbu='adb uninstall'
alias adbs='adb shell'
alias adbl='adb logcat'
alias adbcl='adb logcat -c'
alias adbp='adb push'
alias adbpl='adb pull'
alias adbshot='adb exec-out screencap -p > screen.png'
alias adbr='adb reboot'
alias adbw='adb tcpip 5555'
alias adbc='adb connect'
alias adbk='adb kill-server && adb start-server'
adbpk() { adb shell pm list packages | grep -i "${1:-}"; }
