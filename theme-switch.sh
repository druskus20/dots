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


foot() {
  # initial-color-theme=dark|light
  sed -i "s/^initial-color-theme=.*/initial-color-theme=$DESIRED/" ./foot/.config/foot/foot.ini
  return 0
}

nvim() {
  #opts = {
  #  colorscheme = "catppuccin-macchiato",
  #},

  local file="./nvim/.config/nvim/lua/plugins/colorscheme.lua"
  VARIANT=none
  case "$DESIRED" in
    "dark")
      VARIANT=macchiato
      ;;
    "light")
      VARIANT=latte
      ;;
  esac
  # choose between latte and macchiato - robust pattern  - ignore comments
  sed -i "s/^\(\s*colorscheme\s*=\s*\).*/\1\"catppuccin-$VARIANT\",/" "$file"
  return 0
}


eza() {
  # theme.yml -> ./gruvbox-dark.yml
  local file="./eza/.config/eza/theme.yml"
  ln -sf "./eza/.config/eza/gruvbox-$DESIRED.yml" "$file"
  return 0
}

mako() {
  #background-color=#303030
  #[urgency=critical]
  #background-color=#cc241d
 
  DESIRED_COLOR=none
  case "$DESIRED" in
    "dark")
      DESIRED_COLOR="#303030"
      ;;
    "light")
      DESIRED_COLOR="#ebdbb2"
      ;;
  esac

  local  file="./mako/.config/mako/config"

  # just match the one not in a section
  awk -v color="$DESIRED_COLOR" '
    /^\[/ {
      section = 1
    }

    !section && /^background-color=/ {
      sub(/=.*/, "=" color)
    }

    { print }
  ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
  return 0
}

git_delta() {
  #  config.delta -> ./config.delta.dark
  local file="./git/.config/git/config.delta"
  ln -sf ${file}.${DESIRED} "$file"
}

bat() {
  #--theme="Gruvbox Dark"
  file="./bat/.config/bat/config"

  VARIANT=none
  case "$DESIRED" in
    "dark")
      VARIANT="Dark"
      ;;
    "light")
      VARIANT="Light"
      ;;
  esac
  sed -i "s/^--theme=.*/--theme=\"Gruvbox $VARIANT\"/" "$file"
  "./bat/.config/bat/rebuild-cache.sh" 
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
    "dark")
      VARIANT=vicinae-dark
      ;;
    "light")
      VARIANT=gruvbox-light
      ;;
  esac

}

start_bard() {
  case "$DESIRED" in
    "dark")
      pkill bard; sleep 1
      bard_oled & disown
      ;;
    "light")
      pkill bard; sleep 1
      bard run & disown
      ;;
  esac
}

system_theme() {
  # system theme for things like chrome
  gsettings set org.gnome.desktop.interface color-scheme prefer-${DESIRED}
}

tmux_zsh() {
  # configured in zsh with export TMUX_THEME="oled|light|dark"
  local file="./zsh/.config/zsh/.zshrc"
  sed -i "s/^export TMUX_THEME=.*/export TMUX_THEME=$DESIRED/" "$file"
}

               

echo "Switching to $DESIRED theme.."

echo "Foot"; foot
echo "Nvim"; nvim 
echo "Eza"; eza
echo "Mako"; mako
echo "Git Delta"; git_delta
echo "Bat"; bat 
echo "Vicinae"; vicinae
#echo "Swww"; swww        
echo "Bard"; start_bard
echo "System"; system_theme
echo "Tmux"; tmux_zsh
