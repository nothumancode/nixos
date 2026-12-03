# tmux, set up around Neovim and coding agents. The same on NixOS, NixOS-WSL
# and other Linux.
#
# - Geist theme, from Neovim's colors/geist.lua. The status line sits at the
#   top, opposite Neovim's at the bottom, and its session block changes colour
#   with the mode as Neovim's mode block does: blue after the prefix key,
#   purple in copy mode.
# - Ctrl+h/j/k/l move between tmux panes and Neovim windows as one grid (the
#   Neovim side is neovim/lua/config/tmux.lua).
# - Agents: a window's tab shows a spinner while Claude Code or pi works in
#   it, a question mark while one waits for you, and a bell once one finishes
#   while you're in another window. The right of the status line counts them
#   across all sessions. Claude Code reports through hooks and pi through an
#   extension, both below.
# - One session per project, picked with prefix f or `t` in the shell. Sessions
#   are saved every 10 minutes and come back when tmux next starts, e.g. after
#   `wsl --shutdown` (tmux-resurrect and tmux-continuum).
# - Copies reach the system clipboard: Windows from WSL, Wayland or X11 on
#   Linux, and the terminal's clipboard through OSC 52 (also over SSH).
#
# Keys. The prefix is Ctrl+a; press it twice to send Ctrl+a itself (in Neovim,
# that's increment).
#   Ctrl+h/j/k/l          move to the pane or Neovim window in that direction;
#                         with none that way, or when zoomed, the program gets
#                         the key (Ctrl+l clears, Ctrl+k deletes to line end)
#   prefix Ctrl+h/j/k/l   send the key to the program regardless
#   prefix h/j/k/l        move; prefix H/J/K/L resize (repeatable)
#   prefix | or -         split right or down, in the pane's directory
#   prefix c              new window in the pane's directory
#   prefix Space          previous window
#   prefix Tab, S-Tab     find a window, a session (tmux's switcher)
#   prefix f              open a project or session (Ctrl-x in the list kills one)
#   prefix s              session tree
#   prefix t              scratch terminal in a popup; prefix t again hides it
#   prefix a              agents: go to one, or start Claude Code or pi
#   prefix b              next window whose bell rang (an agent finished or waits)
#   prefix v              copy mode: v selects, Ctrl+v for a block, y copies;
#                         dragging with the mouse copies too
#   prefix F              hints over paths, URLs, hashes...: a letter copies,
#                         Shift+letter pastes, Ctrl+letter opens
#   prefix z              zoom the pane
#   prefix x, prefix X    close the pane, the session
#   prefix Ctrl+s, Ctrl+r save, restore sessions now
#   prefix r              reload the config
#   prefix ?              every key
#
# Also a package, `nix run .#tmux`, below.
{ config, ... }:
let
  module = config.flake.modules.homeManager.tmux;
in
{
  # tmux with this config, without Home Manager or an install: `nix run .#tmux
  # -- <args>` here, `nix run github:nothumancode/nixos#tmux` anywhere (on a
  # server over SSH, say). It runs a server of its own, on the socket "nix-run",
  # apart from any tmux the machine already runs, and saves sessions to
  # ~/.local/state/nix-run/tmux. The agents menu (prefix a) starts the `claude`
  # and `pi` on PATH, if any.
  perSystem =
    {
      homeConfig,
      homeFilesIn,
      pkgs,
      ...
    }:
    let
      hm = homeConfig [
        module
        { programs.tmux.resurrectDir = "$HOME/.local/state/nix-run/tmux/resurrect"; }
      ];
    in
    {
      packages.tmux = pkgs.writeShellApplication {
        name = "tmux";
        text = ''
          # Plugins and the shells in its panes run `tmux`: this one, the server's
          # own version.
          export PATH=${hm.programs.tmux.package}/bin:$PATH
          # Programs in its panes (TERM=tmux-256color) find that terminal's entry
          # where the system has none, as on macOS. The empty first entry keeps the
          # system's own.
          export TERMINFO_DIRS=''${TERMINFO_DIRS:-}:${pkgs.ncurses}/share/terminfo
          exec tmux -L nix-run -f ${homeFilesIn hm ".config/tmux"}/tmux.conf "$@"
        '';
      };
    };

  flake.modules.homeManager.tmux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Nerd Font icons in the status line, as in neovim/default.nix. Set false
      # for plain text.
      nerdFont = true;

      # Programs that count as agents: the prefix a menu starts them, and lists
      # their panes. Claude Code and pi also report their state (see the end).
      agents = [
        "claude"
        "pi"
      ];

      # Geist, from neovim/colors/geist.lua.
      c = {
        bg = "#0a0a0a";
        surface = "#111111"; # status line, popups, menus
        surface2 = "#161616"; # cursor line
        surface3 = "#222222"; # current window, selections
        border = "#2e2e2e";
        muted = "#454545";
        subtle = "#6e6e6e";
        dim = "#a1a1a1";
        fg = "#ededed";
        white = "#ffffff";
        blue = "#52a8ff";
        vercel = "#0070f3";
        pink = "#f75f8f";
        purple = "#bf7af0";
        green = "#62c073";
        amber = "#f5a524";
        red = "#ff6166";
        teal = "#0ac7b4";
        visual = "#15304f";
        search = "#0b3a6e";
      };

      # The character at a code point, e.g. glyph "f120".
      glyph = code: builtins.fromJSON ''"\u${code}"'';

      icon =
        if nerdFont then
          {
            session = glyph "f120" + " "; # nf-fa-terminal
            folder = glyph "f07c" + " "; # nf-fa-folder_open
            host = glyph "f233" + " "; # nf-fa-server
            zoom = glyph "f065"; # nf-fa-expand
            bell = glyph "f0f3"; # nf-fa-bell
            waiting = glyph "f059"; # nf-fa-question_circle
          }
        else
          {
            session = "";
            folder = "";
            host = "@";
            zoom = "Z";
            bell = "!";
            waiting = "?";
          };

      # A braille spinner, the kind Claude Code and pi draw.
      spinner = lib.concatMapStringsSep "," glyph [
        "280b"
        "2819"
        "2839"
        "2838"
        "283c"
        "2834"
        "2826"
        "2827"
        "2807"
        "280f"
      ];

      tmux = config.programs.tmux.package;

      # Formats (man tmux, FORMATS). They go in single quotes in tmux.conf, where
      # tmux doesn't expand $ or \.

      shells = "^(ba|z|fi|da)?sh$";

      # Is the pane running Neovim? Its name is nvim, or Neovim set @pane-is-vim
      # (config/tmux.lua), which also covers it running under git or sudoedit. The
      # flag of a Neovim that was killed is ignored once the shell is back.
      isVim = "#{||:#{m/r:^n?vim$,#{pane_current_command}},#{&&:#{@pane-is-vim},#{!:#{m/r:${shells},#{pane_current_command}}}}}";

      agentFilter = "#{||:#{@agent_state},#{m/r:^(${lib.concatStringsSep "|" agents})$,#{pane_current_command}}}";

      # An agent waits for you: it said so through tmux-agent-status and is still
      # running.
      waiting = "#{&&:#{==:#{@agent_state},waiting},#{!:#{m/r:${shells},#{pane_current_command}}}}";
      # An agent works: it said so, or shows an OSC 9;4 progress bar, and its pane
      # printed something in the last 10 seconds (agents animate while they work).
      # The time limit also covers Claude Code being interrupted, which runs no
      # hook.
      working = "#{&&:#{||:#{==:#{@agent_state},working},#{==:#{pane_pb_state},indeterminate},#{==:#{pane_pb_state},normal}},#{e|<:#{t/d:pane_last_output_time},10}}";

      inWindow = cond: "#{P:#{?${cond},1,}}";
      count = cond: "#{n:#{S:#{W:#{P:#{?${cond},x,}}}}}";
      countWindows = cond: "#{n:#{S:#{W:#{?${cond},x,}}}}";

      # The mode block, like Neovim's: white, blue after the prefix key, purple in
      # copy mode, red while the panes are synchronized.
      modeStyle = "fg=#{?client_prefix,${c.white},${c.bg}} bg=#{?client_prefix,${c.vercel},#{?pane_in_mode,${c.purple},#{?synchronize-panes,${c.red},${c.fg}}}} bold";

      windowFlags = lib.concatStrings [
        "#{?window_zoomed_flag,#[fg=${c.dim}] ${icon.zoom},}"
        "#{?${inWindow waiting},#[fg=${c.amber}] ${icon.waiting},#{?${inWindow working},#[fg=${c.blue}] #{A:${spinner}},}}"
        "#{?window_bell_flag,#[fg=${c.amber}] ${icon.bell},}"
      ];

      # Agents in every session: waiting, working, and windows whose bell rang.
      agentSummary = lib.concatStrings [
        "#{?#{e|>:${count waiting},0},#[fg=${c.amber}]${icon.waiting} ${count waiting}  ,}"
        "#{?#{e|>:${count working},0},#[fg=${c.blue}]#{A:${spinner}} ${count working}  ,}"
        "#{?#{e|>:${countWindows "window_bell_flag"},0},#[fg=${c.amber}]${icon.bell} ${countWindows "window_bell_flag"}  ,}"
      ];

      statusLeft = "#[${modeStyle}] ${icon.session}#{=/24/…:session_name} #[default] ";
      statusRight = lib.concatStrings [
        agentSummary
        "#[fg=${c.subtle}]#{?#{I/e:SSH_CONNECTION},${icon.host}#h  ,}"
        "#[fg=${c.dim} bg=${c.surface3}] ${icon.folder}#{b:pane_current_path} "
        "#[${modeStyle}] %H:%M "
      ];

      fzfColors = lib.concatStringsSep "," [
        "bg:${c.surface}"
        "bg+:${c.surface3}"
        "gutter:${c.surface}"
        "preview-bg:${c.surface}"
        "fg:${c.dim}"
        "fg+:${c.fg}"
        "query:${c.fg}"
        "hl:${c.blue}"
        "hl+:${c.blue}"
        "prompt:${c.blue}"
        "pointer:${c.pink}"
        "marker:${c.pink}"
        "info:${c.subtle}"
        "header:${c.subtle}"
        "border:${c.border}"
        "separator:${c.border}"
        "scrollbar:${c.muted}"
      ];

      # Scripts. The WSL ones share wsl-interop.sh, which also runs in shells
      # inside tmux (programs.bash below).
      wslInterop = builtins.readFile ./wsl-interop.sh;

      clipboardCopy = pkgs.writeShellApplication {
        name = "tmux-clipboard-copy";
        text = wslInterop + builtins.readFile ./clipboard-copy.sh;
      };

      open = pkgs.writeShellApplication {
        name = "tmux-open";
        runtimeInputs = [
          tmux
          pkgs.coreutils
          pkgs.gnused
        ];
        text = wslInterop + builtins.readFile ./open.sh;
      };

      agentStatus = pkgs.writeShellApplication {
        name = "tmux-agent-status";
        runtimeInputs = [ tmux ];
        text = builtins.readFile ./agent-status.sh;
      };

      piExtension = pkgs.replaceVars ./pi-agent-status.ts {
        agentStatus = "${agentStatus}/bin/tmux-agent-status";
      };

      # git, for the preview only, is the one on PATH: wherever this config is
      # installed there is one, and pinning it would make `nix run .#tmux` 390 MB.
      sessionizer = pkgs.writeShellApplication {
        name = "tmux-sessionizer";
        runtimeInputs = [
          tmux
          pkgs.coreutils
          pkgs.fd
          pkgs.fzf
          pkgs.gnugrep
          pkgs.gnused
        ];
        text = ''
          fzf_colors=${lib.escapeShellArg fzfColors}
        ''
        + builtins.readFile ./sessionizer.sh;
      };

      # tmux-resurrect saves each pane's command line, and for Nix programs that's a
      # store path, e.g. /nix/store/...-neovim-unwrapped-0.12.6/bin/nvim. Keep only
      # the program's name ("nvim file.txt"): a restore then runs the current,
      # configured program, and resurrect recognises nvim as one to restart.
      resurrectNormalize = pkgs.writeShellScript "tmux-resurrect-normalize" ''
        exec ${pkgs.gnused}/bin/sed -i -E \
          's#/nix/store/[a-z0-9]{32}-[^/[:space:]]+/(libexec/[^/[:space:]]+|bin)/([^/[:space:]]+)#\2#g' "$1"
      '';

      # prefix a: the agents menu. A menu expands formats in its commands when it
      # opens, so they're escaped (##{) to be expanded when the command runs.
      agentMenu =
        let
          escape = lib.replaceStrings [ "#{" ] [ "##{" ];
          item =
            name: key: command:
            "'${name}' ${key} { ${escape command} }";
          # Typed into a new shell, so direnv loads the project's environment first.
          start =
            name:
            let
              key = lib.substring 0 1 name;
              run = "-c '#{pane_current_path}' ; send-keys '${name}' Enter";
            in
            [
              (item "${name}: split right" key "split-window -h -l 45% ${run}")
              (item "${name}: new window" (lib.toUpper key) "new-window ${run}")
            ];
        in
        lib.concatStringsSep " \\\n  " (
          [
            "display-menu -T '#[align=centre fg=${c.dim}] agents ' -x C -y C"
            (item "Go to an agent" "a" "choose-tree -Zw -f '${agentFilter}'")
            "''"
          ]
          ++ lib.concatMap start agents
        );

      # Ctrl+h/j/k/l. Neovim gets the key and crosses into tmux itself at its edge.
      navigate = key: direction: edge: ''
        bind -n C-${key} if -F '#{||:${isVim},#{${edge}},#{window_zoomed_flag}}' 'send-keys C-${key}' 'select-pane -${direction}'
        bind -T copy-mode-vi C-${key} if -F '#{${edge}}' "" 'select-pane -${direction}'
        bind C-${key} send-keys C-${key}
      '';
    in
    {
      options.programs.tmux.resurrectDir = lib.mkOption {
        type = lib.types.str;
        default = "${config.xdg.stateHome}/tmux/resurrect";
        description = ''
          Where tmux-resurrect saves sessions. It expands $HOME and ~ when it
          runs, so the path needn't be known when the config is built.
        '';
      };

      config = {
        programs.tmux = {
          enable = true;
          terminal = "tmux-256color";
          prefix = "C-a";
          keyMode = "vi";
          mouse = true;
          baseIndex = 1;
          escapeTime = 10;
          historyLimit = 50000;
          focusEvents = true; # Neovim rereads files agents changed when you come back
          clock24 = true;
          customPaneNavigationAndResize = true; # prefix h/j/k/l and H/J/K/L
          resizeAmount = 5;
          # Keep the socket in /tmp/tmux-$UID rather than $XDG_RUNTIME_DIR, which
          # logind removes when your last login session ends (on WSL, possibly when
          # the last terminal closes), leaving tmux running but unreachable.
          secureSocket = false;
          # Everything is set here; tmux-sensible would only add its own keys.
          sensibleOnTop = false;

          plugins = [
            {
              plugin = pkgs.tmuxPlugins.resurrect;
              extraConfig = ''
                set -g @resurrect-dir '${config.programs.tmux.resurrectDir}'
                set -g @resurrect-capture-pane-contents on
                set -g @resurrect-pane-contents-area visible
                set -g @resurrect-hook-post-save-layout '${resurrectNormalize}'
              '';
            }
            {
              # Hints over the screen's paths, URLs, hashes, IPs... (prefix F, bound
              # below instead of its own prefix F and prefix J, which would replace
              # resizing). Its styles take only 256-colour codes: Geist's amber,
              # blue, grey and purple, near enough.
              plugin = pkgs.tmuxPlugins.fingers;
              extraConfig = ''
                set -g @fingers-enable-bindings 0
                set -g @fingers-main-action '${clipboardCopy}/bin/tmux-clipboard-copy'
                set -g @fingers-ctrl-action '${open}/bin/tmux-open'
                set -g @fingers-show-copied-notification 1
                set -g @fingers-hint-style 'fg=colour214,bold'
                set -g @fingers-highlight-style 'fg=colour75'
                set -g @fingers-backdrop-style 'fg=colour242'
                set -g @fingers-selected-hint-style 'fg=colour141,bold'
                set -g @fingers-selected-highlight-style 'fg=colour141'
              '';
            }
          ];

          extraConfig = ''
            # Terminal ------------------------------------------------------------
            # Rex and Windows Terminal (on WSL) report TERM=xterm-256color. Tell tmux
            # they do true colour, undercurl (Neovim's diagnostics and spelling),
            # hyperlinks, synchronized output and extended keys, which let Shift+Enter
            # reach Claude Code and pi as a key of its own.
            set -s terminal-features[90] 'xterm*:RGB:usstyle:hyperlinks:sync:extkeys'
            set -s extended-keys on
            set -s extended-keys-format csi-u
            # Programs inside (Neovim, Claude Code) can set the clipboard with OSC 52,
            # and send escape sequences through to the terminal (images, notices).
            set -s set-clipboard on
            set -s copy-command '${clipboardCopy}/bin/tmux-clipboard-copy'
            set -g allow-passthrough on
            set -g set-titles on
            set -g set-titles-string '#S · #W'
            # New panes take these from the terminal that last attached: WSL's socket
            # for running Windows programs, and the Rex block tmux is in.
            set -g update-environment[90] WSL_INTEROP
            set -g update-environment[91] REX_BLOCK

            # Windows and panes ----------------------------------------------------
            set -g renumber-windows on
            set -g detach-on-destroy off # closing a session's last window moves to another session
            set -g display-time 2000
            set -g status-interval 5
            # Name windows after their program, or a shell's directory.
            set -g automatic-rename on
            set -g automatic-rename-format '#{?#{m/r:${shells},#{pane_current_command}},#{b:pane_current_path},#{pane_current_command}}'
            # Bells (agents ring one when they finish or need you) flag the window
            # when you're in another; the terminal only hears those.
            set -g monitor-bell on
            set -g bell-action other
            set -g visual-bell off

            # Theme: Geist ---------------------------------------------------------
            # tmux's own colours (modes, prompts, the switcher), and dark for the
            # panes' sake whatever the terminal reports.
            set -s theme dark
            set -s dark-theme-black '${c.bg}'
            set -s dark-theme-white '${c.fg}'
            set -s dark-theme-light-grey '${c.dim}'
            set -s dark-theme-dark-grey '${c.surface3}'
            set -s dark-theme-red '${c.red}'
            set -s dark-theme-green '${c.green}'
            set -s dark-theme-yellow '${c.amber}'
            set -s dark-theme-blue '${c.blue}'
            set -s dark-theme-magenta '${c.purple}'
            set -s dark-theme-cyan '${c.teal}'

            set -g status-position top
            set -g status-justify left
            set -g status-style 'bg=${c.surface},fg=${c.dim}'
            set -g status-left-length 40
            set -g status-right-length 120
            set -g status-left '${statusLeft}'
            set -g status-right '${statusRight}'
            set -g window-status-separator ""
            set -g window-status-style default
            set -g window-status-current-style default
            set -g window-status-last-style default
            set -g window-status-bell-style default
            set -g window-status-activity-style default
            set -g window-status-format ' #[fg=${c.muted}]#I #[fg=${c.subtle}]#W${windowFlags} '
            set -g window-status-current-format '#[bg=${c.surface3}] #[fg=${c.subtle}]#I #[fg=${c.fg} bold]#W#[nobold]${windowFlags} '

            set -g message-style 'bg=${c.surface},fg=${c.fg},#{?#{m/r:(^|#,)IS(PANE|MODE)($|#,),#{prompt_flags}},,fill=${c.surface}}'
            set -g message-command-style 'bg=${c.surface},fg=${c.amber},#{?#{m/r:(^|#,)IS(PANE|MODE)($|#,),#{prompt_flags}},,fill=${c.surface}}'
            set -g prompt-cursor-colour '${c.blue}'

            set -g pane-border-style 'fg=${c.border}'
            set -g pane-active-border-style 'fg=#{?pane_in_mode,${c.purple},#{?synchronize-panes,${c.red},${c.blue}}}'
            set -g pane-scrollbars modal
            set -g pane-scrollbars-style 'bg=${c.surface},fg=${c.muted},width=1,pad=0'
            set -g fill-character '#{?is_inside,#[bg=${c.surface}] ,#[fg=${c.border}]·}'
            set -g display-panes-active-colour '${c.blue}'
            set -g display-panes-colour '${c.muted}'
            set -g clock-mode-colour '${c.blue}'

            set -g popup-style 'bg=${c.surface},fg=${c.fg}'
            set -g popup-border-style 'bg=${c.surface},fg=${c.border}'
            set -g popup-border-lines rounded
            set -g menu-style 'bg=${c.surface},fg=${c.fg}'
            set -g menu-selected-style 'bg=${c.surface3},fg=${c.white},bold'
            set -g menu-border-style 'bg=${c.surface},fg=${c.border}'
            set -g menu-border-lines rounded
            set -g tree-mode-selection-style 'bg=${c.surface3},fg=${c.white}'
            set -g tree-mode-border-style 'fg=${c.border}'
            set -g switch-mode-match-style 'fg=${c.blue},bold'

            # Copy mode looks like Neovim: its selection, search and line numbers.
            set -g mode-style 'noattr,bg=${c.visual},fg=${c.fg}'
            set -g copy-mode-selection-style 'bg=${c.visual}'
            set -g copy-mode-match-style 'bg=${c.search},fg=${c.fg}'
            set -g copy-mode-current-match-style 'bg=${c.vercel},fg=${c.white}'
            set -g copy-mode-mark-style 'bg=${c.surface3}'
            set -g copy-mode-position-style 'bg=${c.surface3},fg=${c.dim}'
            set -g copy-mode-current-line-style 'bg=${c.surface2}'
            set -g copy-mode-line-numbers hybrid
            set -g copy-mode-line-number-style 'fg=${c.muted}'
            set -g copy-mode-current-line-number-style 'fg=${c.fg},bold'

            # Keys -------------------------------------------------------------------
            # prefix r reloads the file this config was read from: ~/.config/tmux/tmux.conf
            # from Home Manager, the store's copy under `nix run .#tmux`.
            set -gF @config-file '#{current_file}'
            bind r { source-file -F '#{@config-file}' ; display-message 'Reloaded tmux.conf' }

            ${navigate "h" "L" "pane_at_left"}
            ${navigate "j" "D" "pane_at_bottom"}
            ${navigate "k" "U" "pane_at_top"}
            ${navigate "l" "R" "pane_at_right"}

            bind | split-window -h -c '#{pane_current_path}'
            bind % split-window -h -c '#{pane_current_path}'
            bind - split-window -v -c '#{pane_current_path}'
            bind '"' split-window -v -c '#{pane_current_path}'
            bind c new-window -c '#{pane_current_path}'
            bind Space last-window
            bind b next-window -a
            bind X confirm-before -p 'Kill session #S? (y/n)' kill-session

            bind v copy-mode
            bind -T copy-mode-vi v send-keys -X begin-selection
            bind -T copy-mode-vi C-v send-keys -X rectangle-toggle
            bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel
            bind -T copy-mode-vi Y send-keys -X copy-pipe-end-of-line-and-cancel
            bind F run-shell -b '#{@fingers-cli} start #{pane_id}'

            bind f display-popup -E -w 80% -h 70% -b rounded -T '#[align=centre fg=${c.dim}] projects ' '${sessionizer}/bin/tmux-sessionizer'
            # The scratch session, attached from inside the popup. A popup's command
            # isn't a format, so the server's socket comes from $TMUX.
            bind t {
              if -F '#{==:#{session_name},scratch}' {
                detach-client
              } {
                display-popup -E -w 80% -h 75% -b rounded -T '#[align=centre fg=${c.dim}] scratch ' -d '#{pane_current_path}' 'env -u TMUX tmux -S "''${TMUX%%,*}" new-session -A -s scratch \; set-option status off'
              }
            }
            bind a ${agentMenu}

            # tmux-continuum: save every 10 minutes, restore when the server starts.
            # Loaded last, as it hooks its autosave into status-right.
            set -g @continuum-save-interval 10
            set -g @continuum-restore on
            run-shell ${pkgs.tmuxPlugins.continuum.rtp}
          '';
        };

        home.packages = [ sessionizer ];
        home.shellAliases.t = "tmux-sessionizer";

        # Shells in tmux on WSL outlive the terminal that started the tmux server,
        # and with it the socket that runs Windows programs (Neovim's clipboard,
        # rex). Check it before each prompt.
        programs.bash.initExtra = ''
          if [[ -n ''${TMUX:-} && -n ''${WSL_DISTRO_NAME:-} ]]; then
            ${wslInterop}
            PROMPT_COMMAND="fix_wsl_interop''${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
          fi
        '';

        # Agents report what they're doing to tmux-agent-status (see windowFlags).
        programs.claude-code.settings.hooks =
          let
            report = args: [
              {
                hooks = [
                  {
                    type = "command";
                    command = "${agentStatus}/bin/tmux-agent-status ${args}";
                    timeout = 5;
                  }
                ];
              }
            ];
          in
          {
            UserPromptSubmit = report "working";
            # After a permission prompt is answered.
            PostToolUse = report "working";
            PostToolUseFailure = report "working";
            Notification = map (hook: hook // { matcher = "permission_prompt|elicitation_dialog"; }) (
              report "waiting --bell"
            );
            Stop = report "idle --bell";
            StopFailure = report "idle --bell";
            SessionEnd = report "idle";
          };

        home.file."${config.programs.pi-coding-agent.configDir}/extensions/tmux-agent-status.ts".source =
          piExtension;
      };
    };
}
