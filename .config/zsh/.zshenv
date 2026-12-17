export ZDOTDIR=$HOME/.config/zsh

setopt no_global_rcs

export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export XDG_DATA_HOME=$HOME/.local/share

#export ASDF_DATA_DIR="$HOME/.asdf"
export PNPM_HOME="$HOME/.local/share/pnpm"

typeset -U path
path=(
    $HOME/.local/bin (N-/)
    $HOME/bin (N-/)
    $HOME/akitools/bin/darwin-arm64 (N-/)
    $HOME/akitools (N-/)
    $HOME/ctf/ida/bin (N-/)

    $HOME/.cargo/bin (N-/)
    $HOME/.docker/bin (N-/)
    #$HOME/.opam/default/bin (N-/)
    #$HOME/.pub-cache/bin (N-/)
    #$HOME/go/bin (N-/)
    $PNPM_HOME/bin (N-/)

    $HOME/Library/Android/sdk/cmdline-tools/latest/bin (N-/)
    $HOME/Library/Android/sdk/platform-tools (N-/)
    $HOME/Library/Android/sdk/emulator (N-/)

    #$ASDF_DATA_DIR/shims  (N-/)

    /opt/homebrew/share/google-cloud-sdk/bin  (N-/)

    /opt/homebrew/bin  (N-/)
    /opt/homebrew/sbin  (N-/)

    #$HOME/src/chromium.googlesource.com/chromium/tools/depot_tools (N-/)

    /usr/local/bin  (N-/)
    /usr/local/sbin (N-/)
    /usr/bin        (N-/)
    /usr/sbin       (N-/)
    /bin            (N-/)
    /sbin           (N-/)
)
