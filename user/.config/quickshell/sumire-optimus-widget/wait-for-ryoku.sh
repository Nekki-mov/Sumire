#!/usr/bin/bash

deadline=$((SECONDS + 12))

while (( SECONDS < deadline )); do
    layers=$(timeout 1s hyprctl layers 2>/dev/null) || layers=""

    if [[ "$layers" == *"namespace: ryoku-widgets,"* ]]; then
        echo "[Optimus] Ryoku desktop layer ready."
        sleep 0.3
        exit 0
    fi

    sleep 0.2
done

echo "[Optimus] Desktop layer not detected; continuing."
exit 0
