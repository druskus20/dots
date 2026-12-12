#!/bin/sh

profile=$(gdbus call --system \
    --dest org.freedesktop.UPower.PowerProfiles \
    --object-path /org/freedesktop/UPower/PowerProfiles \
    --method org.freedesktop.DBus.Properties.Get \
    org.freedesktop.UPower.PowerProfiles ActiveProfile |
    sed "s/.*'\([^']*\)'.*/\1/")

if [ "$profile" != "balanced" ]; then
    notify-send -u critical "Power profile warning" "Currently using: $profile"
fi
