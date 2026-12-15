{
  userConfig,
  pkgs,
  lib,
  homeDir,
  codex,
  tablezz,
  wm-dash,
  agent-orchestrator,
  ...
}: let
  # Shared programs are imported on every platform. Platform-specific programs
  # (programs-darwin / programs-linux) are imported by the flake.
  shared = builtins.map (name: ../programs/${name}) (builtins.attrNames (builtins.readDir ../programs));

  scripts = [../scripts];
in {
  imports = shared ++ scripts;

  # Home-Manager configuration for the user's home environment
  home = {
    username = "${userConfig.name}";
    homeDirectory = homeDir;
    shell.enableFishIntegration = true;
    stateVersion = "25.05";
  };

  # Ensure common packages are installed
  home.packages = with pkgs; [
    biome
    black
    bottom
    cargo-nextest
    curl
    dig
    docker
    eza
    fd
    ffmpeg
    fzf
    gh
    google-cloud-sdk
    gws
    jq
    yq
    kubectl
    kubelogin
    lazydocker
    marksman
    moreutils # sponge etc
    ripgrep
    rsync
    tokei # Count lines of code
    uv # Python package manager
    viddy # Better watch
    tdf # terminal pdf viewer
    sd # Better sed
    presenterm # terminal based slideshow tool

    tree
    llm # cli tool for any language model
    dive # cli tool for viewing docker images

    ollama
    flutter

    # cli AI agents
    # claude wrapped so node.js is on PATH inside claude-code sessions,
    # and its Bash tool uses nix bash (not macOS bash 3.2 or zsh)
    (symlinkJoin {
      name = "claude-code-with-node";
      paths = [claude-code];
      nativeBuildInputs = [makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/claude \
          --prefix PATH : ${lib.makeBinPath [nodejs_26]} \
          --set CLAUDE_CODE_SHELL ${bash}/bin/bash
      '';
    })
    codex.packages.${pkgs.stdenv.hostPlatform.system}.default

    tablezz.packages.${pkgs.stdenv.hostPlatform.system}.default # postgres table viewer
    wm-dash.packages.${pkgs.stdenv.hostPlatform.system}.default # workmux agent dashboard
    agent-orchestrator.packages.${pkgs.stdenv.hostPlatform.system}.default # claude code threads in tmux, run with ao
  ];
}
