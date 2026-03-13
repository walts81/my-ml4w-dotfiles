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

#############################
### for Desktop or Laptop ###

# hypr
ln -sfn ./hypr/shared/scripts/chrome-special.py ~/.config/hypr/scripts/chrome-special.py
rm -f ~/.config/hypr/hypridle.conf
rm -f ~/.config/hypr/conf/custom.conf
rm -f ~/.config/hypr/conf/keyboard.conf
rm -f ~/.config/hypr/conf/animations/default.conf
rm -f ~/.config/hypr/conf/decorations/default.conf
ln -sfn ./hypr/shared/conf/custom.conf ~/.config/hypr/conf/custom.conf
ln -sfn ./hypr/shared/conf/keyboard.conf ~/.config/hypr/conf/keyboard.conf
ln -sfn ./hypr/shared/conf/animations/default.conf ~/.config/hypr/conf/animations/default.conf
ln -sfn ./hypr/shared/conf/decorations/default.conf ~/.config/hypr/conf/decorations/default.conf

# .local/bin scripts/executables
cp local-bin/* ~/.local/bin/

# zsh
rm -f ~/.config/zshrc/20-customization
ln -sfn ./zsh/20-customization ~/.config/zshrc/20-customization
rm -f ~/.zshrc_custom
ln -sfn ./zsh/.zshrc_custom ~/.zshrc_custom
ln -sfn ./zsh/.config/zsh ~/.config/zsh

# walker/elephant
rm -rf ~/.config/elephant
rm -rf ~/.config/walker

### Desktop ONLY ###
if [ "$is_desktop" = true ]; then
  rm -f ~/.config/hypr/conf/cursor.conf
  ln -sfn ./hypr/desktop/conf/cursor.conf ~/.config/hypr/conf/cursor.conf
fi

###################
### Laptop ONLY ###
if [ "$is_laptop" = true ]; then
  # todo - stuff for laptop
  :
fi

##########################################################
### Stow:                                              ###
###    for either things that we've removed completely ###
###    or for things that ML4W doesn't have by default ###
stow -S bash elephant swappy walker wezterm
