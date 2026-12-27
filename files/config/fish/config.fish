set -U fish_greeting
set -e EMACSLOADPATH
set -gx NIXPKGS_ALLOW_UNFREE 1
set -gx NIXPKGS_ALLOW_INSECURE 1
set -gx OLLAMA_MODELS /mnt/AI/ollama/models
set -gx OLLAMA_API_KEY ollama-local
set -g direnv_fish_mode disable_arrow
set -gx NODE_PATH ~/.npm-packages/lib/node_modules
# set -gx OLLAMA_CONTEXT_LENGTH 262144

set -g fish_pager_color_selected_background --background=#B22323
set -g fish_pager_color_prefix --foreground=#FFFFFF
set -g fish_pager_color_completion --foreground=#FFFFFF
set -g fish_pager_color_description --foreground=#B22323
set -g fish_color_quote "#C3636C"
set -g fish_color_end "#ffff33"
set -g fish_color_error "#999999"
set -g fish_color_autosuggestion "#999999"
set -g fish_color_selection "#ffffff" --background=#B22323

function fish_clipboard_copy
    set -l data (commandline --current-selection)
    if test -z "$data"
        set data (commandline)
    end
    if type -q wl-copy
        printf '%s' "$data" | wl-copy </dev/null >/dev/null 2>&1 &
        disown
    else if type -q xclip
        printf '%s' "$data" | xclip -selection clipboard </dev/null >/dev/null 2>&1 &
        disown
    else if type -q xsel
        printf '%s' "$data" | xsel --clipboard --input </dev/null >/dev/null 2>&1 &
        disown
    end
end

function fish_user_key_bindings
    bind ctrl-space -m selecting begin-selection repaint-mode

    bind -M selecting left backward-char
    bind -M selecting right forward-char
    bind -M selecting up up-or-search
    bind -M selecting down down-or-search
    bind -M selecting ctrl-left backward-word
    bind -M selecting ctrl-right forward-word
    bind -M selecting home beginning-of-line
    bind -M selecting end end-of-line

    bind -M selecting ctrl-space -m selection_frozen repaint-mode

    bind -M selecting alt-w fish_clipboard_copy end-selection -m default repaint-mode
    bind -M selection_frozen alt-w fish_clipboard_copy end-selection -m default repaint-mode
    bind -M selection_frozen ctrl-c fish_clipboard_copy end-selection -m default repaint-mode

    bind -M selection_frozen ctrl-space end-selection -m default repaint-mode
    bind -M selecting escape end-selection -m default repaint-mode
    bind -M selection_frozen escape end-selection -m default repaint-mode
end

function fish_prompt
    set -l pwd_display (prompt_pwd | string replace -r '^~/?' ':')
    set -l badges
    set -q fish_private_mode; and set -a badges '󰣯'
    if set -q IN_NIX_SHELL
        set -a badges ''
    else if set -q GUIX_ENVIRONMENT
        set -a badges ''
    else
        set -a badges ''
    end
    fish_is_root_user; and set -a badges ''
    set_color --bold
    echo -n '['
    set_color normal
    echo -n (string join ':' -- $badges)
    set_color --bold
    echo -n ']['
    set_color normal
    echo -n "$pwd_display"
    set_color --bold
    echo -n ']'
    set_color normal
    echo -n ': '
end

fish_add_path -g ~/.npm-packages/bin

status is-interactive; or return

bind \cw backward-kill-word

if type -q zoxide
    zoxide init fish --cmd cd | source
end

alias q exit
alias l 'eza --icons'
alias ls 'eza --icons'
alias la 'eza --icons -l -r -A -T -L=1'
alias ll 'eza --icons -a'
alias tree 'eza --icons -T -L=1000'
alias cls clear
alias ask '$HOME/.scripts/askai.sh'
alias chafa '$HOME/.scripts/imagePreviewInTheTerminal.sh'
alias home-rebuild 'home-manager switch --flake /etc/nixos#puppy'
alias home-garbage "home-manager expire-generations '-1 days'"
alias rebuild-unsafe 'doas nixos-rebuild switch --option sandbox false --flake /etc/nixos#snowflake'
alias garbage 'doas nix-collect-garbage -d'
alias ns 'cached-nix-shell --run fish --keep NIXPKGS_ALLOW_UNFREE --keep NIXPKGS_ALLOW_INSECURE'
alias ns2 'nix-shell --run fish'
alias nss nix-search
alias no manix
alias nix-options manix
alias nixbuild "echo 'Did you mean `buildnix`?'"
alias repair 'doas nix-store --verify --repair'
alias nix-generations 'doas nix-env -p /nix/var/nix/profiles/system --list-generations'

alias hf hyfetch
alias pf 'pridefetch -f trans --width 11'
alias mf microfetch
alias ff fastfetch
alias ffl 'fastfetch --logo-type kitty --logo'
alias pef pfetch
alias of onefetch
alias grokfetch 'fastfetch --logo-width 40 --logo-height 20 --logo-padding-left 0 --logo-padding-right 0 --logo ~/.config/fastfetch/images/grokfetch.png'
alias lsbOsRelease 'lsb_release -sd'
alias e 'nixmacs -nw'
alias vim 'nixmacs -nw'
alias ripgrep rg
alias fireswitch "nix-shell -p firefox --run 'firefox -no-remote -ProfileManager'"
alias tarShow 'tar tvf'
alias tarUnzip 'tar xvf'
alias gamingmode 'gamemoderun mangohud'
alias gamingmodeDevour 'devour gamemoderun mangohud'
alias animescript '$HOME/.scripts/animescript.sh'
alias bible kjv
alias img 'chafa'
alias kitten-img 'kitten icat --use-window-size 380,380,380,380'
alias explorer yazi
alias poke 'pokeget --hide-name'
alias weather 'curl wttr.in/Berlin'
alias wetter 'curl wttr.in/Berlin'
alias htop 'btm --theme nord'
alias i viewnior
alias iftop bandwhich
alias xdg-desktop-portal-restart restartXdgDesktopPortal
alias gc 'git clone'
alias ctluu 'systemctl --user'
alias ctl systemctl
alias find-duplicate-images findDuplicateImages
alias picom-no-frame-pacing 'picom --backend glx --no-frame-pacing'
alias wp 'feh --bg-fill'
alias fpak-run 'flatpak run --share=network --socket=fallback-x11 --socket=x11 --nosocket=wayland'
alias fpak-install 'flatpak install --user'
alias cleanflatpak 'flatpak uninstall --unused'
alias forcekill 'kill -9'
alias forcekillname 'pkill -KILL -x'
alias size 'du -sh'
alias analogcity 'ssh lowlife@45.79.250.220'
alias shreddy 'shred -z -u -v --iterations=1'
alias cake 'flatpak run com.cakewallet.cake_wallet'
alias pistol dragon-drop
alias mullvad-manager '~/.scripts/mvmg.sh'
alias radminstart 'doas systemctl start zerotierone'
alias zerotierstart 'doas systemctl start zerotierone'
alias torstart 'doas systemctl start tor'
alias radminstop 'doas systemctl stop zerotierone'
alias zerotierstop 'doas systemctl stop zerotierone'
alias torstop 'doas systemctl stop tor'
alias radminstatus 'doas systemctl status zerotierone'
alias zerotierstatus 'doas systemctl status zerotierone'
alias torstatus 'doas systemctl status tor'
alias dosa 'doas'
alias cp 'rsync -ah --progress'
alias clock "clock-rs --color red --hide-seconds --bold --fmt '%A, %d.%m.%Y'"
alias guix-garbage 'guix gc'
alias nonet 'unshare -n --map-current-user'
alias search "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history"
alias nvidia-system-monitor-qt qnvsm
alias ml '$HOME/.scripts/modellist.sh'
alias v 'unshare -n --map-current-user vlc --loop --repeat'
alias haskellCompile 'ghc -o Program Main.hs'
alias unshell '$HOME/.scripts/unshell.sh'

function ol
    command ls $argv
end
function oldls
    command ls $argv
end
function ola
    command ls -r -A $argv
end

function ols
    command ollama ls | awk 'NR==1 {print "NAME\tSIZE"; next} {print $1 "\t" $3$4}' | column -t
end

function olrun
    set -lx OLLAMA_NOHISTORY 1
    command ollama run $argv[1] --think=false --hidethinking $argv[2..]
end

function alpaca --description "Run pre-defined/saved Ollama Model"
    set -l model_file "$HOME/.duriosmodel"

    if not test -f "$model_file"
        echo "Error: No default model found at $model_file. Run your selector script first." >&2
        return 1
    end

    read -l model < "$model_file"
    ollama run "$model" --think=false --hidethinking $argv
end

function ollama-pick
    $HOME/.scripts/pick.sh
end

function s
    command eza \
        --icons \
        --group-directories-first \
        -l1 \
        -lh \
        -lm \
        -lsname \
        --no-permissions \
        --no-user \
        --time-style +" %H:%M 󰸘 %d.%m.%y" \
        $argv
end

function sa
    command eza \
        --icons \
        -ha \
        --group-directories-first \
        -l1 \
        -lh \
        -lm \
        -lsname \
        --no-permissions \
        --no-user \
        --time-style +" %H:%M 󰸘 %d.%m.%y" \
        $argv
end

function g
    if test "$argv[1]" = s
        git status
        git remote -v
        echo "$(git branch --list)"
    end
    if test "$argv[1]" = c
        if test "$argv[2]"
            git clone "$argv[2]"
        end
    end
    if test "$argv[1]" = aa
        git add .
    end
    if test "$argv[1]" = co
        read -P "() commit: " value
        if test -z "$value"
            echo "() Error: No commit message provided."
        else
            git commit -m "$value"
        end
    end
    if test "$argv[1]" = p
        git push -u origin main
        or git push -u origin bleeding
        or git push -u origin master
    end
end

function nis
    nix-search --details --max-results 3 --search "$argv"
end

function generations
    echo -e 'NixOS Generations:\n'
    and doas nix-env --list-generations --profile /nix/var/nix/profiles/system
    and echo -e '\nHome-Manager Generations:\n'
    and command ls -l ~/.local/state/nix/profiles/ | grep home-manager
end

function home-generations
    command ls -l ~/.local/state/nix/profiles/ | grep home-manager $argv
end

function mp4
    yt-dlp -f "bv*+ba/best" --quiet --progress --merge-output-format mp4 --user-agent "Mozilla/5.0" --retries 20 -o "%(title)s.%(ext)s" --cookies-from-browser firefox $argv
end
function mp41
    yt-dlp -f "bv*+ba/best" --quiet --progress --merge-output-format mp4 --user-agent "Mozilla/5.0" --retries 20 -o "%(title)s.%(ext)s" --cookies-from-browser firefox $argv
end
function mp42
    yt-dlp -S vcodec:h264,res,acodec:aac -o "%(title)s.%(ext)s" $argv
end
function mp43
    yt-dlp --quiet --progress -f 'bestvideo+bestaudio' -o '%(title)s.%(ext)s' $argv
end
function mp44
    yt-dlp -f "bv*+ba/best" --quiet --progress --merge-output-format mp4 --user-agent "Mozilla/5.0" --retries 20 -o "%(title)s.%(ext)s" $argv
end

function fetch
    echo -e 'mf => Microfetch\npf => Pridefetch\nhf => Hyfetch\nff => Fastfetch\npef => Pfetch\nof => OneFetch'
end

function gf
    fastfetch --pipe false --logo Guix $argv | sed 's/NixOS 25.11 (Xantusia)/Guix System/g'
end

function distro
    cat /etc/*-release | grep 'PRETTY_NAME' | cut -c 13- | sed 's/"//g'
end

function deToSv
    trans de:sv "$argv"
end
function enToSv
    trans en:sv "$argv"
end
function svToDe
    trans sv:de "$argv"
end
function svToEn
    trans sv:en "$argv"
end

function cargorun
    env RUSTFLAGS='-Awarnings' cargo run $argv
end

function findstring
    grep -rni -- "$argv" *
end

function lsfind
    find . -name $argv
end

function wineosu
    env WINEPREFIX=$HOME/.wine-osu wine64 $argv
end

function winethirtytwo
    env WINEPREFIX=$HOME/.wine-thirtytwo wine $argv
end

function ipinfo
    curl ipinfo.io | jq .
end

function findDuplicateImages
    findimagedupes -R -- . $argv
end

function restartXdgDesktopPortal
    pkill -f xdg-desktop-portal
    systemctl --user restart xdg-desktop-portal
    systemctl --user restart xdg-desktop-portal-gnome
end

function guix-update
    guix pull
    and guix package --upgrade
    and guix gc $argv
end

function ollamaExtra
    env OLLAMA_MODELS=/extra/DotOllamaModels ollama serve
end

function oser
    env OLLAMA_MODELS=/mnt/AI/ollama/models OLLAMA_CONTEXT_LENGTH=81920 OLLAMA_FLASH_ATTENTION=1 OLLAMA_KV_CACHE_TYPE=q8_0 ollama serve $argv
end

function tarZip
    echo 'Arg1: Archive.tar.gz, Arg2: Full Path of the Folder'
    tar -czvf $argv
end

function zipCreate
    echo 'Arg1: Archive.zip, Arg2: Folder/'
    zip -r $argv
end

function encryptunmount
    echo "encryptunmount /mnt/Decrypted"
    fusermount -u $argv[1]
end

function encryptmount
    echo "encryptmount /mnt/Encrypted /mnt/Decrypted"
    encfs $argv[1] $argv[2]
end

function compressMp4To10MB
    ffmpeg -i $argv -b:v 1000k -c:a aac -b:a 128k resultingVideoCompressed.mp4
end

function pic
    timg $argv --center '--title=%b' --grid=4 -p k
end

function batsimple
    command bat --style=plain --decorations=always --color=always --theme=base16 --pager=less --paging=auto --wrap=auto $argv
end

function bat
    command bat --style full --theme=TwoDark --pager=less --paging=auto --wrap=auto $argv
end

function mpv
    command mpv \
        --volume=0 \
        --loop-playlist=inf \
        --mute=yes \
        $argv
end

function mpv2
    command mpv \
        --vo=gpu \
        --volume=0 \
        --mute=yes \
        --loop-playlist=inf \
        --gpu-context=wayland \
        $argv
end

function mp3
    set -l input_conf (mktemp)
    printf '%s\n' 'UP add volume 5' 'DOWN add volume -5'  > $input_conf

    command mpv --input-conf=$input_conf \
        --no-config \
        --volume=25 \
        --force-window=no \
        --loop-playlist=inf \
        --audio-display=no \
        --no-video $argv

    set -l status_code $status
    rm -f $input_conf
    return $status_code
end

function feh
    command feh --geometry --ignore-aspect --recursive --auto-zoom --zoom fill --scale-down --slideshow-delay '-1' --font 'SourceCode Pro for Powerline' --image-bg '#000000' --auto-reload $argv
end

function pqiv
    command pqiv \
        --action='toggle_scale_mode(5)' \
        --bind-key='p { goto_file_relative(-1) }' \
        --bind-key='n { goto_file_relative(1) }' \
        --bind-key='r { rotate_right() }' \
        --bind-key='l { toggle_slideshow() }' \
        --slideshow-interval=1 \
        --hide-info-box \
        --background-pattern=black \
        --end-of-files-action=wrap-no-reshuffle \
        $argv
end

function rebuild
    if test $(hostname) = "hailstorm"
        doas nixos-rebuild switch --flake '/etc/nixos#hailstorm' --no-update-lock-file $argv
    else
        doas nixos-rebuild switch --flake '/etc/nixos#snowflake' $argv 2>| grep -vE \
            '^evaluation warning|Please migrate to the new structured attribute set format|See the module documentation for examples|The old string format will be removed|This will soon not be possible' >&2
        return $pipestatus[1]
    end
end

function networkStatus
    echo -e "\n -> Current Main Route:"
    ip route get 1.1.1.1
    echo -e "\n -> Default IP Route:"
    ip route show default
    echo -e "\n -> NetworkManager Active Devices:"
    nmcli connection show --active
    echo -e "\n -> Network-Capable Devices:"
    ip a | grep -E "UP|MULTICAST" | sed '/LOOPBACK/d' | sed '/virbr/d' | awk '{print $2}' | sed 's/://g'
end

function tmpmacs
    tmux new-session -f /etc/nixos/files/config/tmux/user.conf \
        -D \
        -s "Temporary" \
        'TERM=xterm-old nixmacs-client -c -nw -q --eval "(load-file \"\/etc\/nixos\/files\/scripts\/temporary.el\")"' \
        $argv
end

function c
    if set -q argv[1]; and string match -q -- 'd*' $argv[1]
        builtin cd (string replace -r -- '^d' '' $argv[1])
    else
        echo "Usage: c d<directory>"
    end
end

function echoout
    cat -- $argv[1]
end

function nixgens
    echo "NixOS Generations:"
    doas nix-env --list-generations --profile /nix/var/nix/profiles/system
    echo "Home-Manager Generations:"
    home-manager generations
    echo
end

function clean
    doas nix-store --gc
    doas nix-collect-garbage -d
    nix store optimise
end

function ports
    doas ss -tulnp | awk '
        NR==1 {print; next}
        {printf "%-5s %-20s %-30s %-30s %s\n", $1, $5, $6, $7, $9}'
end

function edit
    set -l file (fzf)
    test -n "$file"; or return
    emacs -nw $file
end

function translate
    trans -brief :en $argv
end

function move
    command mv $argv &
    set -l pid $last_pid
    progress -mp $pid
    wait $pid
end

function trash
    set -l file $argv[1]
    set -l dir $HOME/.local/share/Trash/files
    mkdir -p $dir
    mv $file $dir
    echo "Moved $file to Trash."
end

function serve
    set -l port 8000
    if set -q argv[1]
        set port $argv[1]
    end
    nix-shell -p python3 --run "python3 -m http.server $port"
end

function backup
    if not set -q argv[1]
        echo "Usage: backup <File>"
        return 1
    end
    set -l stamp (date +%Y%m%d_%H%M%S)
    command cp -r -- $argv[1] "$argv[1].$stamp.backup"
end

function touch
    command touch $argv
    for arg in $argv
        if string match -q -- '*.sh' $arg; and test -f $arg
            chmod a+x -- $arg
        end
    end
end

function ec
    if test $(command -v nixmacs-client)
        command nixmacs-client -c -nw $argv
        for arg in $argv
            if string match -q -- '*.sh' $arg; and test -f $arg
                chmod a+x -- $arg
            end
        end
    else
        command guix shell emacs-pgtk -- emacsclient -c -nw $argv
        for arg in $argv
            if string match -q -- '*.sh' $arg; and test -f $arg
                chmod a+x -- $arg
            end
        end
    end
end

function guix
    if test "$USER" != root; and functions -q fenv
        for profile in \
            $HOME/.config/guix/current \
            $HOME/.guix-profile \
            /var/guix/profiles/per-user/puppy/guix-profile
            if test -f $profile/etc/profile
                fenv "GUIX_PROFILE='$profile'; . '$profile/etc/profile'" 2>/dev/null
            end
        end
    end
    command guix $argv
end

direnv hook fish | source
