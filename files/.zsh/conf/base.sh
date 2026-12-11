# ########################################
# Alias
# ########################################

alias fd='find ./ -type f -print | xargs grep'
alias git='git stash list; git'
alias gitbr='git branch -r --merged origin/develop | grep -v -E "develop|master"'
alias gitl="git log --pretty='format:%C(yellow)%h %C(green)%cd %C(cyan)[%ae] %C(reset)%s %C(red)%d' --date=iso"
alias save_cmd='history -1 >> ~/Desktop/command_log.sh'
alias tmux='tmux -2'
alias vi='vi -u NONE -N'

alias act='source ~/Scripts/activate.sh'
alias fmt_python='~/.pyenv/versions/global/bin/python ~/Scripts/fmt_python.py'
alias radio='~/Projects/github.com/itkr/my-radio/play.py'

# ls (Linux)
if [ "$(uname)" = 'Linux' ]; then
    alias ls='ls --color=auto -F'
fi

# ls (Mac OSX)
if [ "$(uname)" = 'Darwin' ]; then
    alias ls='ls -FG'
fi

# Linux pbcopy
if (! which pbcopy > /dev/null); then
    if which xsel > /dev/null; then
        alias pbcopy='xsel -b'
    fi
fi


# ########################################
# Base Config
# ########################################

export LANG=ja_JP.UTF-8
# export LANG=C.UTF-8

# ########################################
# History
# ########################################

export HISTSIZE=10000
# export HISTFILESIZE=$HISTSIZE
export SAVEHIST=$HISTSIZE

function share_history {
    history -a
    history -c
    history -r
}
PROMPT_COMMAND='share_history'
# shopt -u histappend

function hisrank {
    history | awk '{print $2;}' | sort | uniq -c | sort -r | head -n 15
}

# ########################################
# Prompt
# ########################################

export PROMPT='[%*] %F{cyan}%~%f %F{blue}%#%f '
# export PROMPT='[%*] %F{cyan}%~%f %F{blue}$%f '

# formattedGitBranch() {
#    _branch=`git branch 2>/dev/null | grep '*' | tr -d ' *()'`
#    test -n "$_branch" && echo -e "($_branch)"
# }
# PS1='\[\033[01;34m\]$(formattedGitBranch)\[\033[00m\]\w\$ '

# ########################################
# Tool
# ########################################

hiscopy() {
    history 1 | awk '{$1="";print $0;}' | sort | uniq | fzf --tac | awk '{printf "%s", $0;}' | pbcopy
}

gitb() {
    git branch | fzf | awk '{printf "%s", $NF;}' | pbcopy
}

gitc() {
    branch=$(git branch | fzf | awk '{printf "%s", $NF;}')
    git co ${branch}
}

function gitv {
    # git status -z はパスを引用符で囲まず、リネームは "XY 新パス\0旧パス\0" で出力する
    # fzf には "状態 \x1f 新パス \x1f 旧パス \x1f 表示用文字列" を NUL 区切りで渡す
    local -a recs files
    local i=1 st new old fzf_ver
    # --accept-nth は fzf 0.60.0 で追加された
    if (( ! $+commands[fzf] )); then
        print -u2 'gitv: fzf が見つかりません (0.60.0 以上が必要です)'
        return 1
    fi
    fzf_ver=${${(z)"$(fzf --version)"}[1]}
    autoload -Uz is-at-least
    if ! is-at-least 0.60.0 "$fzf_ver"; then
        print -u2 "gitv: fzf $fzf_ver は古いため使えません (0.60.0 以上が必要です)"
        return 1
    fi
    recs=(${(0)"$(git status -z -uall)"})
    (( $#recs )) || return
    files=(${(0)"$(
        while (( i <= $#recs )); do
            st=${recs[i][1,2]} new=${recs[i][4,-1]} old=
            [[ $st == *[RC]* ]] && old=${recs[++i]}
            print -rn -- "$st"$'\x1f'"$new"$'\x1f'"$old"$'\x1f'"$st $new${old:+  <- $old}"$'\0'
            (( i++ ))
        done |
            fzf -m --read0 --print0 -d $'\x1f' --with-nth 4 --accept-nth 2 --preview '
                st={1} new={s2} old={s3}
                if [ "$st" = "??" ]; then
                    git diff --no-index --color=always -- /dev/null "$new"
                else
                    git diff --color=always -M HEAD -- ${old:+"$old"} "$new"
                fi'
    )"})
    (( $#files )) && vim -- $files
}

# ########################################
# Go
# ########################################

export GOPATH=${HOME}/go
export PATH=${PATH}:${GOPATH}/bin

# ########################################
# bat
# ########################################

export BAT_THEME="TwoDark"

# ########################################
# radigo
# ########################################

# in secret.bash
# export RADIKO_MAIL="" && export RADIKO_PASSWORD=""

# ########################################
# fzf
# ########################################

export FZF_DEFAULT_OPTS='--reverse'

# ########################################
# homebrew
# ########################################

export HOMEBREW_EDITOR=vi
eval "$(/opt/homebrew/bin/brew shellenv)"

# ########################################
# direnv
# ########################################

if (which direnv > /dev/null); then
    eval "$(direnv hook zsh)"
else
    echo "direnv is not installed. Please install direnv to use it."
fi

# export NODE_EXTRA_CA_CERTS=${HOME}/my-company-cert.pem
# export NODE_TLS_REJECT_UNAUTHORIZED=0
# GUI用
# launchctl setenv NODE_TLS_REJECT_UNAUTHORIZED 0
