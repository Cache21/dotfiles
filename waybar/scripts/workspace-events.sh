#!/bin/bash
# Listens to Hyprland IPC events and signals Waybar to refresh workspace modules.

SOCKET="${XDG_RUNTIME_DIR}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"

while true; do
    if [ ! -S "$SOCKET" ]; then
        sleep 1
        continue
    fi

    socat -u "UNIX-CONNECT:$SOCKET" - 2>/dev/null | while IFS= read -r line; do
        case "${line%%>>*}" in
            workspace|activewindow|activewindowv2|openwindow|closewindow|movewindow|focusedmon)
                pkill -RTMIN+11 waybar 2>/dev/null
                ;;
        esac
    done

    # socat disconnected — wait before reconnecting
    sleep 1
done
