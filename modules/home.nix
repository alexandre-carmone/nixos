{ inputs, theme ? "light", ... }:

# Home-manager as a NixOS module, plus the user's home config.
# Catppuccin theming (the flavor follows `theme`), Ghostty, Zellij and the
# Neovim config.
let
  preset = import ./theme.nix theme;
in
{
  home-manager.useUserPackages = true;
  home-manager.useGlobalPkgs = true;
  home-manager.extraSpecialArgs = { inherit inputs; };
  # Back up existing dotfiles instead of overwriting them.
  # Example: a zellij config.kdl written on first run.
  home-manager.backupFileExtension = "backup";

  home-manager.users.alexandre = { pkgs, inputs, lib, config, ... }: {
    imports = [ inputs.catppuccin.homeModules.catppuccin ];
    # Neovim config (LazyVim), cloned once into ~/.config/nvim.
    # A real clone, not a store symlink: lazy.nvim writes lazy-lock.json and
    # LazyVim writes lazyvim.json there, and the config is edited and pushed
    # from any host. An existing ~/.config/nvim is never touched; update it
    # with `git pull`.
    # Fetch is HTTPS, so a fresh host needs no SSH key. Push goes over SSH.
    # No network at activation: it warns, and the next activation retries.
    home.activation.cloneNvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      nvimDir=${lib.escapeShellArg "${config.xdg.configHome}/nvim"}
      if [ ! -e "$nvimDir" ]; then
        run ${pkgs.git}/bin/git clone https://github.com/alexandre-carmone/nvim.git "$nvimDir" \
          && run ${pkgs.git}/bin/git -C "$nvimDir" remote set-url --push origin git@github.com:alexandre-carmone/nvim.git \
          || echo "nvim config: clone failed, will retry at the next activation" >&2
      fi
    '';
    catppuccin.enable = true;
    catppuccin.flavor = preset.flavor;
    catppuccin.accent = "mauve";
    # Ghostty sets its own theme (below). It follows the system color scheme
    # live, instead of a flavor fixed at build time.
    catppuccin.ghostty.enable = false;
    catppuccin.gtk.icon.enable = true;
    catppuccin.cursors.enable = true;
    catppuccin.zellij.enable = true;
    catppuccin.btop.enable = true;
    catppuccin.k9s.enable = true;
    catppuccin.lazygit.enable = true;
    programs.ghostty = {
      enable = true;
      # Ghostty ships both themes. It picks the one matching the OS setting
      # and switches as soon as it changes.
      settings.theme = "light:Catppuccin Latte,dark:Catppuccin Mocha";
    };
    programs.zellij = {
      enable = true;
      # Move Zellij's "Move" mode from Ctrl+h to Ctrl+m.
      # Ctrl+h clashes with nvim's split navigation.
      # This sits on top of the defaults. It only changes the two Ctrl+h binds.
      # Ctrl+m sends the same byte as Enter. It stays separate only because
      # Ghostty and Zellij both use the Kitty keyboard protocol.
      extraConfig = ''
        keybinds {
          shared_except "move" "locked" {
            unbind "Ctrl h"
            bind "Ctrl m" { SwitchToMode "Move"; }
          }
          move {
            unbind "Ctrl h"
            bind "Ctrl m" { SwitchToMode "Normal"; }
          }
        }
      '';
    };
    programs.btop = {
      enable = true;
    };
    programs.k9s = {
      enable = true;
    };
    programs.lazygit = {
      enable = true;
    };
    home.pointerCursor.enable = true;
    home.pointerCursor.gtk.enable = true;
    home.stateVersion = "26.05";
  };
}
