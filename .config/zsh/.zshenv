setopt no_global_rcs

export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export XDG_DATA_HOME=$HOME/.local/share

export PNPM_HOME="$HOME/.local/share/pnpm"
export GOPATH="$HOME/.go"

export EDITOR='vim'
export LANG=en_US.UTF-8

if [[ $OSTYPE == darwin* ]]; then
    export HOMEBREW_CASK_OPTS="--appdir=~/Applications"
    export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
    export HOMEBREW_NO_ANALYTICS=1
    export HOMEBREW_NO_AUTO_UPDATE=1
    export HOMEBREW_PREFIX="/opt/homebrew"
    export HOMEBREW_REPOSITORY="/opt/homebrew"

    typeset -U manpath
    export MANPATH
    typeset -UxT INFOPATH infopath
    manpath=(/opt/homebrew/share/man $manpath '')
    infopath=(/opt/homebrew/share/info $infopath '')

    export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"

    export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
fi

export COMPOSE_BAKE=true
export SBX_NO_TELEMETRY=1

export PERL_BADLANG=0
export PERL_CPANM_OPT="--no-man-pages"

typeset -U path
path=(
    $XDG_DATA_HOME/mise/shims(N-/)

    $HOME/bin(N-/)
    # darwin-arm64, linux-amd64 のようにOSとCPUごとのディレクトリを選ぶ
    $HOME/akitools/bin/${OSTYPE%%[-0-9]*}-${${CPUTYPE/x86_64/amd64}/aarch64/arm64}(N-/)
    $HOME/akitools(N-/)

    $HOME/.cargo/bin(N-/)
    $HOME/.docker/bin(N-/)
    $GOPATH/bin(N-/)
    $PNPM_HOME/bin(N-/)

    $HOME/.local/bin(N-/)

    /opt/homebrew/share/google-cloud-sdk/bin(N-/)
    /opt/homebrew/bin(N-/)
    /opt/homebrew/sbin(N-/)

    /usr/local/bin(N-/)
    /usr/local/sbin(N-/)
    /usr/bin(N-/)
    /usr/sbin(N-/)
    /bin(N-/)
    /sbin(N-/)
)
