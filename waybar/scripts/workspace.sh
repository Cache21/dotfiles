#!/bin/bash
# Outputs workspace info for Waybar custom module.
# Arg $1: workspace number (1-5)
# Icons defined via hex bytes to avoid encoding issues in the source file.

WS_NUM="$1"

# BMP Nerd Font icons (3-byte UTF-8)
TERM=$(printf '\xee\x9e\x95')       # U+E795  terminal
CHROME=$(printf '\xee\x9d\x83')     # U+E743  google chrome
FIREFOX=$(printf '\xee\x9d\x85')    # U+E745  firefox
SPOTIFY=$(printf '\xef\x86\xbc')    # U+F1BC  spotify
NAUTILUS=$(printf '\xef\x81\xbc')   # U+F07C  folder/files
YOUTUBE=$(printf '\xef\x85\xaa')    # U+F16A  youtube
EMAIL=$(printf '\xef\x83\xa0')      # U+F0E0  envelope/email
WHATSAPP=$(printf '\xef\x88\xb2')   # U+F232  whatsapp
CODE=$(printf '\xee\x9c\x8c')       # U+E70C  vscode

# Supplementary plane icons (4-byte UTF-8)
OBSIDIAN=$(printf '\xf3\xb1\x93\xa7')    # U+F14E7
SIGNAL=$(printf '\xf3\xb0\xad\xb9')     # U+F0B79
BITWARDEN=$(printf '\xf3\xb0\x8c\x8b')  # U+F030B
CALENDAR=$(printf '\xf3\xb0\x83\xad')   # U+F00ED
PHOTOS=$(printf '\xf3\xb0\x89\x8f')     # U+F024F
MESSAGES=$(printf '\xf3\xb0\x8d\xa6')   # U+F0366
DEFAULT=$(printf '\xf3\xb0\xa3\x86')    # U+F08C6  generic app
ACTIVE_EMPTY=$(printf '\xf3\xb1\x93\xbb') # U+F14FB active empty

DOT='●'   # U+25CF  inactive workspace dot

get_icon() {
    local class="$1" title="$2"
    case "$class" in
        kitty|Alacritty|foot|com.mitchellh.ghostty) echo "$TERM" ;;
        helium)                                       echo "$CHROME" ;;
        Google-chrome|google-chrome|chromium)         echo "$CHROME" ;;
        firefox)                                      echo "$FIREFOX" ;;
        obsidian)                                     echo "$OBSIDIAN" ;;
        Spotify)                                      echo "$SPOTIFY" ;;
        Signal)                                       echo "$SIGNAL" ;;
        Bitwarden)                                    echo "$BITWARDEN" ;;
        org.gnome.Nautilus|nautilus)                  echo "$NAUTILUS" ;;
        Code|code-oss|code)                           echo "$CODE" ;;
        chrome-web.whatsapp.com__-Default)            echo "$WHATSAPP" ;;
        *)
            [[ "$title" == *YouTube*          ]] && echo "$YOUTUBE"   && return
            [[ "$title" == *WhatsApp*         ]] && echo "$WHATSAPP"  && return
            [[ "$title" == *Gmail*            ]] && echo "$EMAIL"     && return
            [[ "$title" == *Calendar*         ]] && echo "$CALENDAR"  && return
            [[ "$title" == *Google\ Photos*   ]] && echo "$PHOTOS"    && return
            [[ "$title" == *Google\ Messages* ]] && echo "$MESSAGES"  && return
            echo "$DEFAULT"
            ;;
    esac
}

ACTIVE_WS=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id // 1')
WS_CLIENTS=$(hyprctl clients -j 2>/dev/null | jq --argjson ws "$WS_NUM" '[.[] | select(.workspace.id == $ws)]')
COUNT=$(echo "$WS_CLIENTS" | jq 'length')

[ "$WS_NUM" = "$ACTIVE_WS" ] && STATE="active" || STATE="inactive"

if [ "$COUNT" = "0" ]; then
    DOT_CHAR="$DOT"
    [ "$STATE" = "active" ] && DOT_CHAR="$ACTIVE_EMPTY"
    jq -cn --arg t "$DOT_CHAR" --arg s "$STATE" '{"text": $t, "class": [$s, "empty"]}'
else
    ICONS=""
    while IFS=$'\t' read -r CLASS TITLE; do
        ICON=$(get_icon "$CLASS" "$TITLE")
        [ -n "$ICONS" ] && ICONS+=" $ICON" || ICONS="$ICON"
    done < <(echo "$WS_CLIENTS" | jq -r '.[] | "\(.class)\t\(.title)"')
    jq -cn --arg t "$ICONS" --arg s "$STATE" '{"text": $t, "class": [$s, "occupied"]}'
fi
