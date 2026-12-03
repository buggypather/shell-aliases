# shell-aliases / TMX / aliases.sh
# Aliases and small functions for Termux (bash) on Android. No sudo or systemd here.
# Install: run ./install.sh, or add this line to ~/.bashrc:  source ~/.config/shell-aliases/aliases.sh
# Type `aliases` to see what is defined. The termux-* shortcuts need:  pkg install termux-api
# AND the Termux:API app installed from the same source as Termux (F-Droid, or GitHub releases).

# Only for interactive shells.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac

_have() { command -v "$1" >/dev/null 2>&1; }

# ---- this file ----
alias aliases='alias | sort | less'
alias ea='${EDITOR:-nano} "${ALIASES_FILE:-$HOME/.config/shell-aliases/aliases.sh}"'
alias reload='source "${ALIASES_FILE:-$HOME/.config/shell-aliases/aliases.sh}"'
alias h='history | tail -50'
alias hg='history | grep -i'

# ---- moving around (run `tsetup` once so ~/storage exists) ----
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias sd='cd /sdcard'
alias dl='cd ~/storage/downloads'
alias dcim='cd ~/storage/dcim'
alias docs='cd ~/storage/shared/Documents'
alias pics='cd ~/storage/pictures'
alias music='cd ~/storage/music'
alias pre='cd "$PREFIX"'
alias c='clear'
alias q='exit'
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
up() { # up 3  -> cd ../../..
  local n=${1:-1} p=""
  while [ "$n" -gt 0 ]; do p="../$p"; n=$((n-1)); done
  cd "${p:-.}" || return
}

# ---- listing ----
alias ls='ls --color=auto -v'
alias ll='ls -lh'
alias la='ls -lAh'
alias lt='ls -lAht'          # newest first
alias lS='ls -lAhS'          # biggest first
alias lsd='ls -d */ 2>/dev/null'
alias l1='ls -1'

# ---- safety nets ----
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -I --preserve-root'
alias mkdir='mkdir -pv'
alias rmrf='rm -rf'          # no questions asked: spell it out on purpose

# ---- reading and searching ----
alias grep='grep --color=auto'
alias less='less -R'
alias gril='grep -ril'                       # gril text  -> files containing it
ff() { find . -iname "*$1*" 2>/dev/null; }   # find a file by part of its name
psg() { ps -ef | grep -i "[${1:0:1}]${1:1}"; }
alias count='ls -1 | wc -l'
alias path='echo "$PATH" | tr ":" "\n"'
alias now='date "+%Y-%m-%d %H:%M:%S"'

# ---- disk and files ----
alias df='df -h'
alias du='du -h'
alias du1='du -h --max-depth=1 | sort -h'
alias biggest='du -ah . 2>/dev/null | sort -rh | head -20'
alias sha='sha256sum'
alias md5='md5sum'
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
    *.rar)            7z x "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.xz)             unxz "$1" ;;
    *) echo "extract: don't know how to unpack '$1'" >&2; return 1 ;;
  esac
}
alias x='extract'
targz() { tar czf "${1%/}.tar.gz" "${1%/}"; }   # targz folder -> folder.tar.gz
alias zipit='zip -r'

# ---- packages (Termux's pkg) ----
alias upd='pkg update && pkg upgrade'
alias pi='pkg install'
alias prm='pkg uninstall'
alias pse='pkg search'
alias psh='pkg show'
alias pls='pkg list-installed'
alias pclean='pkg autoclean'
alias repo='termux-change-repo'              # a mirror stopped working? pick another here

# ---- Termux itself ----
alias tsetup='termux-setup-storage'          # once: lets Termux see your phone's files (~/storage)
alias tinfo='termux-info'
alias treload='termux-reload-settings'       # after editing termux.properties
alias tprops='${EDITOR:-nano} ~/.termux/termux.properties'
alias tcolors='${EDITOR:-nano} ~/.termux/colors.properties'
alias wakel='termux-wake-lock'               # keep Termux alive with the screen off
alias wakeu='termux-wake-unlock'
# A whole-Termux backup to your phone's storage (needs `tsetup` first). Restore steps: see the README.
alias tbackup='tar -zcf /sdcard/termux-backup-$(date +%Y%m%d).tar.gz -C /data/data/com.termux/files ./home ./usr && echo saved to /sdcard'

# ---- phone things (termux-api) ----
alias battery='termux-battery-status'
alias cpy='termux-clipboard-set'
alias pst='termux-clipboard-get'
alias cpd='pwd | tr -d "\n" | termux-clipboard-set'
alias say='termux-tts-speak'
alias toast='termux-toast'
alias vibe='termux-vibrate -d 300'
alias torch='termux-torch'                   # torch on / torch off
alias wifiinfo='termux-wifi-connectioninfo'
alias wifiscan='termux-wifi-scaninfo'
alias loc='termux-location'
alias share='termux-share'                   # share file  -> Android's share sheet
alias open='termux-open'                     # open file  -> the app Android picks
alias openurl='termux-open-url'
alias photo='termux-camera-photo'            # photo out.jpg
alias vol='termux-volume'
alias bright='termux-brightness'
notify() { termux-notification --title "${1:-Done}" --content "${2:-}"; }   # slowcmd; notify "finished"
alias ding='termux-notification --title "Done" --vibrate 300'

# ---- network ----
alias myip='curl -s https://api.ipify.org; echo'
alias headers='curl -sI'
alias get='curl -LO'
alias ping='ping -c 5'
alias serve='python -m http.server'
alias flushdns='echo "Android keeps its own DNS cache: toggle airplane mode instead"'
alias listen='ss -tln 2>/dev/null || netstat -tln'
alias sshon='sshd && echo "sshd is on: port 8022, user: $(whoami)"'
alias sshoff='pkill sshd && echo "sshd stopped"'
alias sshpub='cat ~/.ssh/id_ed25519.pub | termux-clipboard-set'
alias sshk='ssh-keygen -t ed25519 -C'
alias scpr='scp -r'
weather() { curl -s "wttr.in/${1:-}?0"; }
port() { ss -tuln 2>/dev/null | grep -i ":${1:?port number}\b"; }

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
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all'
alias gsh='git show'
alias gst='git stash'
alias gstp='git stash pop'
alias grs='git restore'
alias grss='git restore --staged'
alias gm='git merge'
alias grb='git rebase'
alias gcp='git cherry-pick'
alias gcl='git clone'
alias gr='git remote -v'
alias gclean='git clean -fdn'               # a dry run: shows what would go
alias groot='cd "$(git rev-parse --show-toplevel)"'
alias ghpr='gh pr create --fill'
alias ghprl='gh pr list'
alias ghweb='gh repo view --web'
alias ghrun='gh run list -L 5'

# ---- npm and Python ----
alias n='npm'
alias nx='npx'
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
alias nout='npm outdated'
alias nls='npm ls --depth=0'
alias nlsg='npm ls -g --depth=0'
alias nrm='rm -rf node_modules'
alias nfresh='rm -rf node_modules && npm install'
alias py='python'
alias venv='python -m venv .venv'
alias va='source .venv/bin/activate'
alias vd='deactivate'
alias pipi='python -m pip install'
alias pipl='python -m pip list'
alias pipf='python -m pip freeze > requirements.txt'
alias pipr='python -m pip install -r requirements.txt'

# ---- adb from Termux (pair this phone with itself: Developer options > Wireless debugging) ----
alias adbpair='adb pair'                     # adbpair 192.168.x.x:PORT  (then type the pairing code)
alias adbc='adb connect'
alias adbd='adb devices'
alias adbs='adb shell'
alias adbi='adb install -r'
alias adbl='adb logcat'
alias adbk='adb kill-server && adb start-server'
