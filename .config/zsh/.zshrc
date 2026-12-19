#zmodload zsh/zprof

export FZF_DEFAULT_OPTS="--no-sort --no-mouse --reverse --ansi --bind=ctrl-r:toggle-sort"
export TIGRC_USER="$XDG_CONFIG_HOME/tig/tigrc"

alias la='ls -la'
if [[ $OSTYPE == darwin* ]]; then
    alias ll='ls -ltrT'
    alias ls='ls -G'
    alias pbc='pbcopy'
    alias pbp='pbpaste'
    alias rm='gmv -f --backup=numbered --target-directory ~/.Trash'
else
    alias ll='ls -ltr --full-time'
    alias ls='ls --color=auto'
    alias rm='mv -f --backup=numbered --target-directory ~/.Trash'
fi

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
alias pe='ce perl -Ilib'
alias prove='ce prove -lvr'
alias py='python'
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
setopt no_list_types
setopt numeric_glob_sort
setopt pushd_ignore_dups

HISTFILE=$ZDOTDIR/.zsh-history
HISTSIZE=1000000
SAVEHIST=1000000
setopt extended_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt share_history

if [ ${UID} = 0 ]; then
    unset HISTFILE
    export SAVEHIST=0
fi

PROMPT="%% "
RPROMPT="%(?..%F{red}%?%f) [%B%(5~,%-2~/.../%2~,%~)%b] %*%1(v| %F{green}%1v%f|)"
SPROMPT="%F{red}Correct%f > '%r' [%BY%bes %BN%bo %BA%bbort %BE%bdit] ? "

autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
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
    $ZDOTDIR/.zsh/zsh-completions/src(N-/)
    $ZDOTDIR/.zsh/completion(N-/)
    $HOME/.docker/completions(N-/)
    /opt/homebrew/share/zsh/site-functions(N-/)
    $fpath
)

autoload -U compinit
compinit -C

WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'
export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34:su=41;30:sg=46;30:tw=42;30:ow=43;30'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' menu select
zstyle ':completion:*:cd:*' ignore-parents parent pwd

autoload -U url-quote-magic
zle -N self-insert url-quote-magic

LISTMAX=10000

bindkey -e
bindkey '^U' kill-whole-line
bindkey '^P' history-beginning-search-backward
bindkey '^N' history-beginning-search-forward

chpwd() {
    local ls_result ls_color=--color=always
    [[ $OSTYPE == darwin* ]] && ls_color=-G
    ls_result=$(CLICOLOR_FORCE=1 COLUMNS=$COLUMNS command ls -atrC $ls_color | sed $'/^\e\[[0-9;]*m$/d')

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

(( $+commands[fzf] )) && source <(fzf --zsh)

fzf-git-branch-activity-checkout() {
    local selected_branch_name=( $(git branch-recent |
      fzf --height 40% |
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

if [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
  source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi

#if type zprof >/dev/null 2>&1; then
#  zprof | less
#fi
