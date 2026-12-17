#zmodload zsh/zprof

export EDITOR='vim'
export LANG=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8
export LC_DATE=C

export HOMEBREW_CASK_OPTS="--appdir=~/Applications"
export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_PREFIX="/opt/homebrew"
export HOMEBREW_REPOSITORY="/opt/homebrew"
export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:"
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"

export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1
export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
export COMPOSE_BAKE=true
export SBX_NO_TELEMETRY=1

export USE_GKE_GCLOUD_AUTH_PLUGIN=True

export FZF_DEFAULT_OPTS="--no-sort --no-mouse --reverse --ansi --bind=ctrl-r:toggle-sort"
export PERL_BADLANG=0
export PERL_CPANM_OPT="--no-man-pages"
export TIGRC_USER="$XDG_CONFIG_HOME/tig/tigrc"

alias la='ls -la'
alias ll='ls -ltrT'
alias ls='ls -G'

alias u='cd ..'
alias uu='cd ../..'
alias uuu='cd ../../..'
alias uuuu='cd ../../../..'

alias ag='rg --smart-case --max-columns=200'
alias cp='cp -i'
alias cpanm='cpanm --notest'
alias dc='docker-compose'
alias g='git'
alias gdb='gdb -q'
alias gist='gistwrapper'
alias grep='grep -i'
alias ipy='ipython'
alias k='kubectl'
alias l='less'
alias mv='mv -i'
alias pbc='pbcopy'
alias pbp='pbpaste'
alias pe='ce perl -Ilib'
alias prove='ce prove -lvr'
alias py='python'
alias rm='gmv -f --backup=numbered --target-directory ~/.Trash'
alias t='tig status'
alias tree='tree -N'
alias v='vi'
alias vi='nvim'
alias vim='nvim'

alias c='sbxwrap claude'
alias sbw='sbxwrap'
alias sbwc='sbxwrap claude'
alias sbxc='sbxwrap claude'
alias sbwx='sbxwrap codex'
alias sbxx='sbxwrap codex'
alias sbwo='sbxwrap opencode'
alias sbxo='sbxwrap opencode'

setopt auto_cd
setopt auto_pushd
setopt correct
setopt list_packed
setopt magic_equal_subst
setopt no_beep
setopt no_list_beep
setopt no_list_types
setopt numeric_glob_sort
setopt prompt_subst
setopt pushd_ignore_dups

HISTFILE=$ZDOTDIR/.zsh-history
HISTSIZE=1000000
SAVEHIST=10000000
setopt extended_history
setopt hist_find_no_dups
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt share_history

if [ ${UID} = 0 ]; then
    unset HISTFILE
    export SAVEHIST=0
fi

PROMPT="%% "
RPROMPT="%(?..%F{red}\$?%f) [%B%(5~,%-2~/.../%2~,%~)%b] %*%1(v| %F{green}%1v%f|)"
SPROMPT="%F{red}Correct%f > '%r' [%BY%bes %BN%bo %BA%bbort %BE%bdit] ? "

autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
#zstyle ':vcs_info:git:*' check-for-changes true
#zstyle ':vcs_info:git:*' stagedstr "+"
#zstyle ':vcs_info:git:*' unstagedstr "-"
#zstyle ':vcs_info:git:*' formats '%s:(%b) %c%u'
#zstyle ':vcs_info:git:*' actionformats '%s:(%b|%a) %c%u'
zstyle ':vcs_info:git:*' formats '%s:(%b)'
zstyle ':vcs_info:git:*' actionformats '%s:(%b|%a)'

__precmd_vcs_info() {
    psvar=()
    vcs_info
    [[ -n "$vcs_info_msg_0_" ]] && psvar[1]="$vcs_info_msg_0_"
}
precmd_functions+=( __precmd_vcs_info )

if [ -e "$ZDOTDIR/.zsh/cache" ]; then
    zstyle ':completion:*' use-cache true
    zstyle ':completion:*' cache-path $ZDOTDIR/.zsh/cache
fi

typeset -U fpath
fpath=(
    $ZDOTDIR/.zsh/zsh-completions/src
    $ZDOTDIR/.zsh/completion
    $HOME/.docker/completions
    /opt/homebrew/share/zsh/site-functions
    $fpath
)

autoload -U compinit
#compinit -u
compinit -C

export WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'
export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34:su=41;30:sg=46;30:tw=42;30:ow=43;30'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' menu select
zstyle ':completion:*:default' menu select
zstyle ':completion:*:cd:*' ignore-parents parent pwd

autoload -U url-quote-magic
zle -N self-insert url-quote-magic

export LISTMAX=10000

bindkey -e
bindkey '^U' kill-whole-line
bindkey '^P' history-beginning-search-backward
bindkey '^N' history-beginning-search-forward

chpwd() {
    local ls_result
    ls_result=$(CLICOLOR_FORCE=1 COLUMNS=$COLUMNS command ls -atrCG | sed $'/^\e\[[0-9;]*m$/d')

    local ls_lines=$(echo "$ls_result" | wc -l | tr -d ' ')

    if [ $ls_lines -gt 10 ]; then
        echo "$ls_result" | head -n 5
        echo '...'
        echo "$ls_result" | tail -n 5
        echo "$(command ls -1 -A | wc -l | tr -d ' ') files exist"
    else
        echo "$ls_result"
    fi
}

__fsel() {
  local cmd="${FZF_CTRL_T_COMMAND:-"command find -L . -mindepth 1 \\( -path '*/\\.*' -o -fstype 'sysfs' -o -fstype 'devfs' -o -fstype 'devtmpfs' -o -fstype 'proc' \\) -prune \
    -o -type f -print \
    -o -type d -print \
    -o -type l -print 2> /dev/null | cut -b3-"}"
  setopt localoptions pipefail 2> /dev/null
  eval "$cmd" | FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} --reverse $FZF_DEFAULT_OPTS $FZF_CTRL_T_OPTS" $(__fzfcmd) -m "$@" | while read item; do
    echo -n "${(q)item} "
  done
  local ret=$?
  echo
  return $ret
}

__fzf_use_tmux__() {
  [ -n "$TMUX_PANE" ] && [ "${FZF_TMUX:-0}" != 0 ] && [ ${LINES:-40} -gt 15 ]
}

__fzfcmd() {
  __fzf_use_tmux__ &&
    echo "fzf-tmux -d${FZF_TMUX_HEIGHT:-40%}" || echo "fzf"
}

fzf-file-widget() {
  LBUFFER="${LBUFFER}$(__fsel)"
  local ret=$?
  zle redisplay
  typeset -f zle-line-init >/dev/null && zle zle-line-init
  return $ret
}
zle     -N   fzf-file-widget
bindkey '^T' fzf-file-widget

fzf-history-widget() {
  local selected num
  setopt localoptions noglobsubst noposixbuiltins pipefail 2> /dev/null
  selected=( $(fc -l 1 |
    FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} $FZF_DEFAULT_OPTS --tac -n2..,.. --tiebreak=index --bind=ctrl-r:toggle-sort $FZF_CTRL_R_OPTS --query=${(q)LBUFFER} +m" $(__fzfcmd)) )
  local ret=$?
  if [ -n "$selected" ]; then
    num=$selected[1]
    if [ -n "$num" ]; then
      zle vi-fetch-history -n $num
    fi
  fi
  zle redisplay
  typeset -f zle-line-init >/dev/null && zle zle-line-init
  return $ret
}
zle -N fzf-history-widget
bindkey '^R' fzf-history-widget

fzf-git-branch-activity-checkout() {
    local selected_branch_name=( $(git branch-recent |
      FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} $FZF_DEFAULT_OPTS" $(__fzfcmd) |
      perl -ne 'print $1 if /(\S+)$/')
    )
    local ret=$?
    if [ -n "$selected_branch_name" ]; then
        BUFFER="git checkout ${selected_branch_name}"
        zle accept-line
    fi
    zle redisplay
    typeset -f zle-line-init >/dev/null && zle zle-line-init
    return $ret
}
zle -N fzf-git-branch-activity-checkout
bindkey '^g' fzf-git-branch-activity-checkout

fzf-ghq() {
    local selected_dir=$(ghq list | fzf --query "$LBUFFER")
    if [ -n "$selected_dir" ]; then
        BUFFER="cd ~/src/${selected_dir}"
        zle accept-line
    fi
    zle clear-screen
}
zle -N fzf-ghq
bindkey '^]' fzf-ghq

ce() { PERL5LIB=local/lib/perl5 PATH="local/bin:$PATH" command $@ }
mcd() { mkdir -p "$@" && eval cd "\"\$$#\"" }

extract() {
  if [ -f $1 ] ; then
      case $1 in
          *.tar.bz2)   tar xvjf $1    ;;
          *.tar.gz)    tar xvzf $1    ;;
          *.tar.xz)    tar xvJf $1    ;;
          *.tar.zst)   tar --zstd -xvf $1 ;;
          *.bz2)       bunzip2 $1     ;;
          *.rar)       unrar x $1     ;;
          *.gz)        gunzip $1      ;;
          *.tar)       tar xvf $1     ;;
          *.tbz2)      tar xvjf $1    ;;
          *.tgz)       tar xvzf $1    ;;
          *.zip)       unzip $1       ;;
          *.Z)         uncompress $1  ;;
          *.7z)        7z x $1        ;;
          *.lzma)      lzma -dv $1    ;;
          *.xz)        xz -dv $1      ;;
          *)           echo "don't know how to extract '$1'..." ;;
      esac
  else
      echo "'$1' is not a valid file!"
  fi
}

eval "$(mise activate zsh --shims)"

if [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
  source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi

#if type zprof >/dev/null 2>&1; then
#  zprof | less
#fi
