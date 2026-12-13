#!/usr/bin/env nix-shell
#! nix-shell -i bash -p mullvad dialog

trap 'rm -f /tmp/my-dialogrc' EXIT
cat > /tmp/my-dialogrc <<'EOF'
use_colors = OFF
use_shadow = OFF
EOF
export DIALOGRC=/tmp/my-dialogrc

status() {
    result=$(mullvad status 2>&1)
    dialog --title "Status" --msgbox "$result" 10 60 3>&1 1>&2 2>&3
}
connect() {
    if [[ "$(mullvad status | awk 'NR==1')" == "Disconnected" ]]; then
        mullvad connect
        dialog --title "Status" --msgbox "Connected VPN." 10 60 3>&1 1>&2 2>&3
    else
        dialog --title "Error" --msgbox "VPN already Connected." 10 60 3>&1 1>&2 2>&3
    fi
}
disconnect() {
    if [[ "$(mullvad status | awk 'NR==1')" == "Connected" ]]; then
        mullvad disconnect
        dialog --title "Status" --msgbox "Disconnected VPN." 10 60 3>&1 1>&2 2>&3
    else
        dialog --title "Error" --msgbox "VPN not Connected." 10 60 3>&1 1>&2 2>&3
    fi
}
select_country() {
    local presetcountries
    presetcountries=$(dialog --clear --backtitle "" --menu "Select a country" 15 40 5 \
                             "ch" "Switzerland (ch)" \
                             "be" "Belgium (be)" \
                             "dk" "Denmark (dk)" \
                             "no" "Norway (no)" \
                             "se" "Sweden (se)" \
                             "all" "Show All" \
                             3>&1 1>&2 2>&3) || return 0
    if [[ "$presetcountries" == "all" ]]; then
        mapfile -t countries < <(
            mullvad relay list |
                grep -E '^[a-zA-Z]' |
                while IFS= read -r line; do
                    code=$(printf '%s\n' "$line" | sed 's/.*(//; s/)//g')
                    name=$(printf '%s\n' "$line" | sed 's/(.*//')
                    printf '%s\t%s\n' "$code" "$name"
                done
        )
        menu=()
        declare -A country_names
        for country in "${countries[@]}"; do
            IFS=$'\t' read -r code name <<< "$country"
            menu+=("$code" "$name")
            country_names["$code"]=$name
        done
        if code=$(dialog --stdout --menu "Select a country" 20 60 12 "${menu[@]}"); then
            if mullvad relay set location "$code"; then
                dialog --msgbox "Successfully Connected to ${country_names[$code]}." 8 50
            else
                dialog --msgbox "Failed to connect to ${country_names[$code]}." 8
                50
                exit 1
            fi
        fi
    else
        case "$presetcountries" in
            "ch") cntname="Switzerland (ch)" ;;
            "be") cntname="Belgium (be)" ;;
            "dk") cntname="Denmark (dk)" ;;
            "no") cntname="Norway (no)" ;;
            "se") cntname="Sweden (se)" ;;
        esac
        mullvad relay set location "$presetcountries"
        dialog --msgbox "Successfully Connected to ${cntname}." 8 50
    fi
}
devices() {
    while true; do
        if ! output=$(mullvad account list-devices --verbose); then
            dialog --title "Error" --msgbox "Could not list Mullvad devices." 8 50
            exit 1
        fi
        records=()
        record=
        while IFS= read -r line; do
            if [[ -z $line ]]; then
                if [[ -n $record ]]; then
                    records+=("$record")
                    record=
                fi
            else
                record+="${record:+$'\n'}$line"
            fi
        done <<< "$output"
        [[ -n $record ]] && records+=("$record")
        menu_args=()
        declare -A details
        for record in "${records[@]}"; do
            name=$(sed -n 's/^Name[[:space:]]*:[[:space:]]*//p' <<< "$record")
            [[ -n $name ]] || continue

            menu_args+=("$name" "")
            details["$name"]=$record
        done
        if ((${#menu_args[@]} == 0)); then
            dialog --title "Devices" --msgbox "No devices found." 8 40
            return 0
        fi
        selected=$(dialog --stdout --title "Mullvad devices" \
                          --menu "Select a device:" 15 55 8 "${menu_args[@]}") || return 0
        dialog --title "$selected" --msgbox "${details[$selected]}" 14 70
    done
}

account() {
    local action input res
    action=$(dialog --clear --backtitle "" --menu "Account" 15 40 5 \
                    "get" "Status" \
                    "login" "Login" \
                    "logout" "Logout" \
                    "quit" "Back" \
                    3>&1 1>&2 2>&3) || return 0

    case "$action" in
        get)
            res=$(mullvad account get 2>&1)
            dialog --title "Info" --msgbox "$res" 14 70 3>&1 1>&2 2>&3
            ;;
        login)
            input=$(dialog --inputbox "Enter your account number:" 8 40 3>&1 1>&2 2>&3) || return 0
            input=${input//[[:space:]]/}
            if [[ $input =~ ^[0-9]+$ ]]; then
                res=$(mullvad account login "$input" 2>&1)
                dialog --title "Login" --msgbox "$res" 10 60 3>&1 1>&2 2>&3
            else
                dialog --title "Error" --msgbox "Please enter digits only." 8 40 3>&1 1>&2 2>&3
            fi
            ;;
        logout)
            res=$(mullvad account logout 2>&1)
            dialog --title "Logout" --msgbox "$res" 10 60 3>&1 1>&2 2>&3
            ;;
        quit)
            return 0
            ;;
    esac
}


while true; do
    choice=$(dialog --clear --colors --backtitle "Mullvad Manager" --menu "Options" 25 60 7 \
                    "Status" "Show Status" \
                    " " " " \
                    "Connect" "Connect" \
                    "Disconnect" "Disconnect" \
                    " " " " \
                    "Select Country" "Select Country" \
                    " " " " \
                    "Account" "Account" \
                    "Devices" "Show Devices" \
                    " " " " \
                    "Quit" "Quit" \
                    3>&1 1>&2 2>&3) || exit 0
    case "$choice" in
        "Status") status ;;
        "Select Country") select_country ;;
        "Connect") connect ;;
        "Disconnect") disconnect ;;
        "Devices") devices ;;
        "Account") account ;;
        "Quit") clear; exit 0 ;;
        *) ;;
    esac
done
