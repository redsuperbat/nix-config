{
  pkgs,
  pkgs-pinned,
  ...
}: {
  # Tmux terminal multiplexer configuration
  programs.tmux = {
    enable = true;
    baseIndex = 1;
    escapeTime = 0;
    shortcut = "a";
    historyLimit = 5000;
    newSession = true;
    keyMode = "vi";
    mouse = true;
    terminal = "screen-256color";
    shell = "${pkgs.fish}/bin/fish";
    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
      {
        plugin = pkgs-pinned.tmuxPlugins.fingers;
        extraConfig = ''
          set -g @fingers-key f
          set -g @fingers-pattern-0 '[\w.%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' # Pattern for emails
        '';
      }
      {
        plugin = resurrect;
        extraConfig = "set -g @resurrect-capture-pane-contents 'on'"; # allow tmux-resurrect to capture pane contents
      }
      {
        plugin = continuum;
        extraConfig = "set -g @continuum-restore 'on'"; # enable tmux-continuum functionality
      }
      {
        plugin = catppuccin;
        extraConfig = ''
          set -g @catppuccin_flavor "macchiato"
          set -g @catppuccin_status_background "none"
          set -g @catppuccin_window_status_style "none"
          set -g @catppuccin_pane_status_enabled "off"
          set -g @catppuccin_pane_border_status "off"
        '';
      }
    ];

    extraConfig = ''
      unbind Space
      unbind C-o
      set -g allow-passthrough on                                                                                        # To render images in tmux panes
      bind-key C-a send-prefix
      bind e run "tmux capture-pane -e -S - -p -J > /tmp/tmux-edit && tmux new-window 'nvim \"+autocmd TermOpen * normal! G\" \"+terminal tail -f -n +1 /tmp/tmux-edit\"'" # Open entire history of pane in neovim with colors, scrolled to bottom
      bind o popup -h 85% -w 85% -E "tmux-file-picker"                                                                   # Open file picker
      bind : popup -w 70 -h 16 -b rounded -S "fg=#8aadf4" -E "tmux-command-palette"           # Floating command palette (centred)
      bind s popup -B -h 85% -w 85% -E "tms switch"                                                                         # Switch between sessions
      bind w new-window -n wm-dash "wm-dash"                                                                               # Agent dashboard in a new window, q closes it
      bind F popup -E "tms"                                                                                             # Run tms to add new session
      bind G popup -E "github_tms"                                                                                       # Run function similar to tms but for github
      bind K run-shell "tms kill"                                                                                        # Kill current
      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r h resize-pane -L 5

      set -g renumber-windows on # renumber all windows when any window is closed
      set -g status-position top # macOS / darwin style

      set -g @thm_bg "#1f1f28"
      set -g popup-style "bg=#1f1f28"

      # Status left look and feel
      set -g status-left-length 100
      set -g status-left ""
      set -ga status-left "#{?client_prefix,#{#[bg=#{@thm_red},fg=#{@thm_bg},bold]  #S },#{#[bg=#{@thm_bg},fg=#{@thm_green}]  #S }}"
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_overlay_0},none]│"
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_maroon}]  #{pane_current_command} "
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_overlay_0},none]#{?window_zoomed_flag,│,}"
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_yellow}]#{?window_zoomed_flag,   ,}"
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_overlay_0},none]│"
      set -ga status-left "#[bg=#{@thm_bg},fg=#{@thm_overlay_0},none] "

      # Status right look and feel
      set -g status-right-length 100
      set -g status-right "#[bg=#{@thm_bg},fg=#{@thm_mauve}, none] #(fish -c 'git branch --show-current | string shorten -m 50') "
      set -ga status-right "#[bg=#{@thm_bg},fg=#{@thm_overlay_0}, none]│"
      set -ga status-right "#[bg=#{@thm_bg},fg=#{@thm_blue}, none] 󱃾 #(kubectl config current-context) "
      set -ga status-right "#[bg=#{@thm_bg},fg=#{@thm_overlay_0}, none]│"
      set -ga status-right "#[bg=#{@thm_bg},fg=#{@thm_yellow}] 󰭦 %Y-%m-%d 󰅐 %H:%M "
      set -ga status-right "#(${pkgs.tmuxPlugins.continuum}/share/tmux-plugins/continuum/scripts/continuum_save.sh)" # re-add continuum autosave hook, overwritten by status-right above

      set -g mouse on # Allows scrolling in windows

      # Set new panes to open in current directory
      bind c new-window -c "#{pane_current_path}"
      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"

      # Configure Tmux
      set -g status-position top
      set -g status-style "bg=#{@thm_bg}"
      set -g status-justify "left"

      # Command prompt (prefix + :) and messages: catppuccin centres them on a transparent bg, which is hard to read
      set -g message-style "bg=#{@thm_surface_0},fg=#{@thm_fg},align=left"
      set -g message-command-style "bg=#{@thm_surface_0},fg=#{@thm_fg},align=left"
      set -gF prompt-cursor-colour "#{@thm_peach}"

      # Pane border look and feel
      setw -g pane-border-status top
      setw -g pane-border-format ""
      setw -g pane-active-border-style "bg=#{@thm_bg},fg=#{@thm_blue}"
      setw -g pane-border-style "bg=#{@thm_bg},fg=#{@thm_surface_0}"
      setw -g pane-border-lines single

      # Window look and feel
      set -wg automatic-rename on
      set -g automatic-rename-format "Window"

      set -g window-status-format " #I#{?#{!=:#{window_name},Window},: #W,} "
      set -g window-status-style "bg=#{@thm_bg},fg=#{@thm_rosewater}"
      set -g window-status-last-style "bg=#{@thm_bg},fg=#{@thm_peach}"
      set -g window-status-activity-style "bg=#{@thm_red},fg=#{@thm_bg}"
      set -g window-status-bell-style "bg=#{@thm_red},fg=#{@thm_bg},bold"
      set -gF window-status-separator "#[bg=#{@thm_bg},fg=#{@thm_overlay_0}]│"

      set -g window-status-current-format " #I#{?#{!=:#{window_name},Window},: #W,} "
      set -g window-status-current-style "bg=#{@thm_peach},fg=#{@thm_bg},bold"

      # Issue in tmux 3.6 https://github.com/Morantron/tmux-fingers/issues/143
      run -b "TERM=$TERM #{@fingers-cli} load-config"
    '';
  };
}
