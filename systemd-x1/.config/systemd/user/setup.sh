#!/bin/sh

SERVICES="
 bard_oled.service
 kanshi.service
 mako.service
 olivine.service
 swaybg.service
 swayidle.service
 vicinae.service
"

for SERVICE in $SERVICES; do
    systemctl enable --user $SERVICE
    systemctl restart --user $SERVICE
done


sleep 1
for SERVICE in $SERVICES; do
    if systemctl --user is-active $SERVICE; then
      echo "$SERVICE is active"
      else
      echo "$SERVICE failed to start"
    fi
done


