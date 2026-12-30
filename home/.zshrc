# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
#ZSH_THEME="robbyrussell"
ZSH_THEME="etandel"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

HYPHEN_INSENSITIVE="true"

ASDF_DIR='/opt/asdf-vm'

export PYENV_ROOT="$HOME/proj/pyenv"
#[[ -s "$HOME/.gvm/scripts/gvm" ]] && source "$HOME/.gvm/scripts/gvm"

# PATH is assembled from candidates. The (N-/) glob qualifier drops any entry
# that is not an existing directory, so a machine missing one simply doesn't get
# it; typeset -U collapses duplicates. zsh keeps $path and $PATH in sync.
typeset -U path
path=(
    $HOME/go/bin
    $HOME/.yarn/bin
    $HOME/.cargo/bin
    $PYENV_ROOT/shims
    $HOME/.local/bin
    /opt/flutter/bin
    /usr/local/bin
    /usr/games
    /usr/bin
    /bin
    /usr/local/sbin
    /usr/sbin
    /sbin
)
path=( $^path(N-/) )
export PATH

# Load an oh-my-zsh plugin only when its tool is installed and the plugin itself
# exists, so the same file works on every machine. This must come after PATH is
# built: python, pip and cargo are only found through the shims and ~/.cargo/bin.
plugins=()
for _spec in \
    archlinux:pacman \
    git:git \
    python:python3 \
    pip:pip \
    pyenv:pyenv \
    rust:cargo \
    golang:go \
    kubectl:kubectl \
    helm:helm \
    aws:aws \
    docker:docker \
    docker-compose:docker-compose \
    pass:pass
do
    if (( $+commands[${_spec##*:}] )) && \
       [[ -d $ZSH/plugins/${_spec%%:*} || -d ${ZSH_CUSTOM:-$ZSH/custom}/plugins/${_spec%%:*} ]]
    then
        plugins+=( ${_spec%%:*} )
    fi
done
unset _spec

source $ZSH/oh-my-zsh.sh

unsetopt autocd

fpath+="~/.zfunc"


export LANG='en_GB.UTF-8'

export EDITOR='nvim'
export PAGER='less'
export LESS='--RAW-CONTROL-CHARS --quit-if-one-screen'

# use bat as man colorizer if it is installed
command -v bat >/dev/null 2>&1 && export MANPAGER="sh -c 'col -bx | bat -l man -p'" && export MANROFFOPT='-c'

export NOOUT='/dev/null'

alias ls='ls --color=auto'
alias la="ls -A"
alias ll="ls -l"
alias lla="ls -lA"

alias wcsnapshot="mplayer tv:// -tv driver=v4l2:width=640:height=480:device=/dev/video0 -frames 1 -vo jpeg"

alias i3lock="i3lock -c 000000"

alias vbox="vbox 2>/dev/null &"

alias clip='xclip -sel clip'

alias untar="tar xvf"

alias vim=nvim

alias ndvim="neovide --fork --maximized"

alias -g -- '--foda-se=--force'


# change backlight to $1 * 100
# brightness as a fraction: chlight .5 -> 50%. No argument prints the current
# level. brightnessctl goes through logind, so this needs no sudo.
chlight(){
    if [[ $1 == "max" ]]; then
        brightnessctl set 100%
    elif [[ -n $1 ]]; then
        brightnessctl set "$(lua -e "print(math.floor(100 * $1))")%"
    else
        brightnessctl info
    fi
}

# manopt cmd opt -> prints the -opt description from `man cmd` 
manopt(){
    man $1 | sed 's/.\x08//g'| sed -n "/^\s\+-\+$2\b/,/^\s*$/p" | sed '$d;';
}

#xgh quote of the day
xghfortune(){
    if [[ -f $1 ]]; then
        cat $1
    else
        curl -s 'http://xgh.herokuapp.com/' | w3m -T text/html | grep '^[0-9]\+\-'
    fi | sort -R | head -n 1
}

#quote xgh if it's a login shell
#if [[ -o login ]]; then
#    echo "\nXGH quote of the the day: \"$(xghfortune /usr/local/share/xghquotes.txt)\""
#fi


git-delete() {
    git branch -d "$@" &&  \
        echo "$@" | xargs -n 1 git push --delete origin
}

git-delete-all-merged() {
    branches=$(git branch --me | \
        egrep -v 'master|develop|main|\*' | \
        tr '\n' ' '
    )
    git-delete ${=branches}

    git remote prune origin
}

git-worktree-rm() {
    git worktree remove "$1" && git branch -d "$1"
}


mkpymod () {
	mkdir -p $1 && touch $1/__init__.py
}


clipclr() {
    echo | clip
    echo | clip -sel prim
}

git-chg-date() {
    YEAR="$1"
    MONTH="$2"
    DAY="$3"
    TIME="$4"
    DATE="$MONTH $DAY $TIME:${(l:2::0:)$(shuf -i 1-59 -n 1)} $YEAR +0200"
    GIT_COMMITER_DATE="$DATE" git commit --amend --date="$DATE"
}

count-words() {
    sed 's/[\/.,]/ /g' $@ | wc -w
}

viclean() { find ${1:-.} -name '.*.sw?' -delete }


has_conflict() {
    rg '<<<|>>>|===='
}

alias frg='rg -F'

retry () {
	while ! $@
	do
		sleep 1
	done
}

rot13(){
    tr 'A-Za-z' 'N-ZA-Mn-za-m'
}

pass-push() {
    pass git push origin master
}

pass-pull() {
    pass git pull origin
}

# shows first occurrence of field name $2 in pass file $1.
# if field is not passed, shows pwd
pass-show-field() {
    pass show "$1" | grep -F "$2" | head -n1 | cut -d: -f2 | tr -d '\n'
}

# sends urgent notification via notify-send.
# message is at $1 and interval in seconds at $2 (defaults to 5 min)
remindmeto() {
    local msg="${1:?usage: remind \"message\" [interval_seconds]}"
    local interval="${2:-300}"
    while true; do
        notify-send -u critical "Reminder" "$msg"
        sleep "$interval"
    done
}

switch-network() {
    iwctl station wlan0 scan && \
        while ! iwctl station wlan0 connect "$1"; do
            sleep 1
        done
}


alrm() {
  ( \speaker-test --frequency $1 --test sine )&
  pid=$!
  \sleep ${2}s
  \kill -9 $pid
}

go-fmt() {
    gofmt -s -w **/*.go
}

pass-get-field() {
    local filename="$1"
    local field="$2"
    pass show "$filename" | \
        if [[ "$field" = 'pwd' ]] || [[ -z $field ]] ; then
            head -n 1
        else
            grep -F "$field" | cut -d: -f2
        fi | \
        tr -d '\n'
}

kebab2camel() {
    sed --regexp-extended 's/-(\w)/\U\1/g'
}

heavy() { systemd-run --user --scope -p MemoryHigh=10G -p MemoryMax=12G -p CPUWeight=20 -- "$@"; }

paqo() {
    name=$1
    shift
    pacman -Qo `which "$name"` $@
}

paqi() {
    pacman -Qi $(paqo "$1" --quiet)
}

# don't let python create __pycache__ or pyc files
export PYTHONDONTWRITEBYTECODE=1

#source ~/proj/luarocks-venv/lvenv.sh

# ssh-agent socket env var
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

# ---- Beginning of project stuff ----

[[ -s "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# ---- End of project stuff ----
