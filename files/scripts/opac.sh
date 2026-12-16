#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p bash libnotify gnused gnugrep

CONFIG="$HOME/.config/naitre/main.conf"

opacity() {
    if grep -q "focused_opacity=1.0" "$CONFIG"; then
        sed -i 's/focused_opacity=1.0/focused_opacity=0.5/' "$CONFIG"
        switch=0
    else
        sed -i 's/focused_opacity=0.5/focused_opacity=1.0/' "$CONFIG"
        switch=1
    fi
    hud-msg -d reload_config

    if [[ "$switch" == "0" ]]; then
        notify-send "Updated Opacity" 'From <b>1.0</b> => 󱎖 <b>0.5</b>!' \
                    --icon $HOME/fogbus-bismut/naitre_logo.png \
                    --app-name "NaitreHUD"
    else
        notify-send "Updated Opacity" 'From <b>0.5</b> => ● <b>1.0</b>!' \
                    --icon $HOME/fogbus-bismut/naitre_logo.png \
                    --app-name "NaitreHUD"
    fi
    unset switch
}
