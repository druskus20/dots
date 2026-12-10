#!/bin/bash

# Hacky script to switch themes everywhere.. 
# Missing some systemd stuff that might need to restart services (i.e. mako?)


DESIRED=none
case "$1" in
  "dark")
    DESIRED=dark
    ;;
  "light")
    DESIRED=light
    ;;
  *)
    echo "Usage: $0 {dark|light}"
    exit 1
    ;;
esac

ln_relative() {
  # ln -sf target file
  local target="$1"
  local file="$2"
  ln -sf "$(realpath --relative-to="$(dirname "$file")" "$target")" "$file"
}

foot() {
  # initial-color-theme=dark|light
  sed -i "s/^initial-color-theme=.*/initial-color-theme=$DESIRED/" ./foot/.config/foot/foot.ini

  case $DESIRED in
    "light") pkill -USR2 foot ;;
    "dark") pkill -USR1 foot ;;
  esac

  return 0
}

do_nvim() {
  #opts = {
  #  colorscheme = "catppuccin-macchiato",
  #},

  local file="./nvim/.config/nvim/lua/plugins/colorscheme.lua"
  VARIANT=none
  case "$DESIRED" in
    "dark") VARIANT=macchiato ;;
    "light") VARIANT=latte ;;
  esac

  # ignore comments
  sed -i "s/^\(\s*colorscheme\s*=\s*\).*/\1\"catppuccin-$VARIANT\",/" "$file"

  # update running instances
  local sock
  for sock in "${XDG_RUNTIME_DIR:-/tmp}"/nvim.*.0; do
    echo "server: $sock"
    [ -S "$sock" ] || continue
    nvim --server "$sock" --remote-expr "execute('colorscheme catppuccin-$VARIANT')" >/dev/null 2>&1 &
  done
  return 0
}


eza() {
  # theme.yml -> ./gruvbox-dark.yml
  local file="./eza/.config/eza/theme.yml"
  local target="./eza/.config/eza/gruvbox-$DESIRED.yml"
  ln_relative "$target" "$file"
  return 0
}

mako() {
  #background-color=#303030
  #text-color=#ebdbb2
  #[urgency=critical]
  #background-color=#cc241d
 
  BG_COLOR=none
  TEXT_COLOR=none
  case "$DESIRED" in
    "dark") BG_COLOR="#303030"; TEXT_COLOR="#ebdbb2" ;;
    "light") BG_COLOR="#ebdbb2"; TEXT_COLOR="#303030" ;;
  esac

  local  file="./mako/.config/mako/config"


  # just match the one not in a section
  awk -v bg_color="$BG_COLOR" -v text_color="$TEXT_COLOR" '
    /^\[/ {
      section = 1
    }

    !section && /^background-color=/ {
      sub(/=.*/, "=" bg_color)
    }

    !section && /^text-color=/ {
      sub(/=.*/, "=" text_color)
    }

    { print }
  ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"


  systemctl --user restart mako.service

}

git_delta() {
  #  config.delta -> ./config.delta.dark
  local file="./git/.config/git/config.delta"
  local target="./git/.config/git/config.delta.${DESIRED}"
  ln_relative "$target" "$file"
}

bat() {
  #--theme="Gruvbox Dark"
  file="./bat/.config/bat/config"

  VARIANT=none
  case "$DESIRED" in
    "dark") VARIANT="Dark" ;;
    "light") VARIANT="Light" ;;
  esac
  sed -i "s/^--theme=.*/--theme=\"Gruvbox $VARIANT\"/" "$file"
  "./bat/.config/bat/rebuild-cache.sh" > /dev/null
}

vicinae() {
  # 
  # "theme": {
  #    "dark": {
  #       "name": "vicinae-dark"
  #    }
  # },

  local file="./vicinae/.config/vicinae/settings.json"
  VARIANT=none
  case "$DESIRED" in
    "dark") VARIANT=vicinae-dark ;;
    "light") VARIANT=gruvbox-light ;;
  esac

  systemctl --user restart vicinae.service

}

start_bard() {
  case "$DESIRED" in
    "dark")
      systemctl --user stop bard.service 
      systemctl --user start bard_oled.service 
      ;;
    "light")
      systemctl --user stop bard_oled.service 
      systemctl --user start bard.service
      ;;
  esac
}

system_theme() {
  # system theme for things like chrome
  gsettings set org.gnome.desktop.interface color-scheme prefer-${DESIRED}
}

tmux_zsh() {
  # configured in zsh with export TMUX_THEME="oled|light|dark"
  local conf="$HOME/.config/tmux/tmux.conf"
  local zshrc="./zsh/.config/zsh/.zshrc"
  VARIANT=none
  case "$DESIRED" in
    "dark") VARIANT=oled ;;
    "light") VARIANT=light ;;
  esac
  sed -i "s/^export TMUX_THEME=.*/export TMUX_THEME=$VARIANT/" "$zshrc"

  
  for sock in /tmp/tmux-"$(id -u)"/*; do
    [ -S "$sock" ] || continue
    t=(tmux -S "$sock")
    "${t[@]}" has-session 2>/dev/null || continue   # skip dead sockets

    # (global + each sessions copy)
    "${t[@]}" set-environment -g TMUX_THEME "$VARIANT"
    for s in $("${t[@]}" list-sessions -F '#{session_id}'); do
      "${t[@]}" set-environment -t "$s" TMUX_THEME "$VARIANT"
    done

    # clear options set with -o / -oF
    "${t[@]}" show -g | grep -oE '^@(thm|catppuccin)_[a-zA-Z_0-9]*' \
      | xargs -r -n1 "${t[@]}" set -gu

    "${t[@]}" source-file "$conf"
    "${t[@]}" refresh-client -S
  done


}

wallpaper() {
  # set wallpaper to dark or light
  local relative_dir="./bg/.config/bg"

  # Run the script from the relative directory to ensure it can find the wallpapers
  (cd $relative_dir && sh "set-bgs.sh" "$DESIRED")
}


echo "Switching to $DESIRED theme.."

echo "Foot"; foot
echo "Nvim"; do_nvim 
echo "Eza"; eza
echo "Mako"; mako
echo "Git Delta"; git_delta
echo "Bat"; bat 
echo "Vicinae"; vicinae
echo "Bard"; start_bard
echo "System"; system_theme
echo "Tmux"; tmux_zsh
echo "Wallpaper"; wallpaper

echo $DESIRED > ${XDG_CONFIG_HOME:-$HOME/.config}/theme
