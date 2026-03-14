#!/bin/bash

set_machine_type() {
  case "${1,,}" in
  d | desktop)
    is_desktop=true
    is_laptop=false
    return 0
    ;;
  l | laptop)
    is_desktop=false
    is_laptop=true
    return 0
    ;;
  *)
    return 1
    ;;
  esac
}

if [ -n "$1" ]; then
  if ! set_machine_type "$1"; then
    echo "Invalid argument: '$1'"
    echo "Usage: $0 [desktop|laptop]"
    exit 1
  fi
else
  while true; do
    read -rp "Is this setup for a Desktop or Laptop? [d/l]: " machine_type
    if set_machine_type "$machine_type"; then
      break
    fi
    echo "Please enter 'd' for Desktop or 'l' for Laptop."
  done
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$SCRIPT_DIR/backups"
RUN_BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$BACKUP_ROOT"

backup_path() {
  local source_path="$1"

  if [ ! -e "$source_path" ] && [ ! -L "$source_path" ]; then
    return 0
  fi

  local normalized_path="${source_path#/}"
  local backup_target="$RUN_BACKUP_DIR/$normalized_path"

  mkdir -p "$(dirname "$backup_target")"
  cp -a "$source_path" "$backup_target"
}

backup_and_remove() {
  local target_path="$1"

  backup_path "$target_path"
  rm -rf "$target_path"
}

#############################
### for Desktop or Laptop ###

# hypr
HYPR_ROOT="$HOME/.config/hypr"
if [ -L "$HYPR_ROOT" ]; then
  HYPR_ROOT="$(readlink -f "$HYPR_ROOT")"
fi

mkdir -p "$HYPR_ROOT/scripts" "$HYPR_ROOT/conf/animations" "$HYPR_ROOT/conf/decorations"

backup_path "$HYPR_ROOT/scripts/chrome-special.py"
ln -sfn "$SCRIPT_DIR/hypr/shared/scripts/chrome-special.py" "$HYPR_ROOT/scripts/chrome-special.py"
backup_and_remove "$HYPR_ROOT/hypridle.conf"
backup_and_remove "$HYPR_ROOT/conf/cursor.conf"
backup_and_remove "$HYPR_ROOT/conf/custom.conf"
backup_and_remove "$HYPR_ROOT/conf/keyboard.conf"
backup_and_remove "$HYPR_ROOT/conf/animations/default.conf"
backup_and_remove "$HYPR_ROOT/conf/decorations/default.conf"
ln -sfn "$SCRIPT_DIR/hypr/shared/conf/cursor.conf" "$HYPR_ROOT/conf/cursor.conf"
ln -sfn "$SCRIPT_DIR/hypr/shared/conf/custom.conf" "$HYPR_ROOT/conf/custom.conf"
ln -sfn "$SCRIPT_DIR/hypr/shared/conf/keyboard.conf" "$HYPR_ROOT/conf/keyboard.conf"
ln -sfn "$SCRIPT_DIR/hypr/shared/conf/animations/default.conf" "$HYPR_ROOT/conf/animations/default.conf"
ln -sfn "$SCRIPT_DIR/hypr/shared/conf/decorations/default.conf" "$HYPR_ROOT/conf/decorations/default.conf"

# .local/bin scripts/executables
cp "$SCRIPT_DIR"/local-bin/* ~/.local/bin/

# zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

OHMY_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [ ! -d "$OHMY_CUSTOM/plugins/zsh-autosuggestions" ]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions \
    "$OHMY_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$OHMY_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
    "$OHMY_CUSTOM/plugins/zsh-syntax-highlighting"
fi

if [ ! -d "$OHMY_CUSTOM/plugins/fast-syntax-highlighting" ]; then
  git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git \
    "$OHMY_CUSTOM/plugins/fast-syntax-highlighting"
fi

if [ ! -d "$OHMY_CUSTOM/themes/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    "$OHMY_CUSTOM/themes/powerlevel10k"
fi

backup_path ~/.config/zshrc/10-theme.zsh
ln -sfn "$SCRIPT_DIR/zsh/10-theme.zsh" ~/.config/zshrc/10-theme.zsh
backup_and_remove ~/.zshrc_custom
ln -sfn "$SCRIPT_DIR/zsh/.zshrc_custom" ~/.zshrc_custom
backup_path ~/.config/zsh
ln -sfn "$SCRIPT_DIR/zsh/.config/zsh" ~/.config/zsh

# walker/elephant
backup_and_remove ~/.config/elephant
backup_and_remove ~/.config/walker

### Desktop ONLY ###
if [ "$is_desktop" = true ]; then
  ln -sfn "$SCRIPT_DIR/hypr/desktop/hypridle.conf" "$HYPR_ROOT/hypridle.conf"
fi

###################
### Laptop ONLY ###
if [ "$is_laptop" = true ]; then
  ln -sfn "$SCRIPT_DIR/hypr/laptop/hypridle.conf" "$HYPR_ROOT/hypridle.conf"
  backup_and_remove "$HYPR_ROOT/hyprlock.conf"
  ln -sfn "$SCRIPT_DIR/hypr/laptop/hyprlock.conf" "$HYPR_ROOT/hyprlock.conf"
fi

##########################################################
### Stow:                                              ###
###    for either things that we've removed completely ###
###    or for things that ML4W doesn't have by default ###
backup_and_remove ~/.bash_aliases
backup_and_remove ~/.config/elephant
backup_and_remove ~/.config/swappy
backup_and_remove ~/.config/walker
backup_and_remove ~/.config/wezterm
stow -S bash elephant swappy walker wezterm
