{...}: {
  programs.lazygit = {
    enable = true;
    settings = {
      promptToReturnFromSubprocess = false;
      git.overrideGpg = true;
      git.diffRenderers = [
        {command = "delta --paging=never";}
      ];
    };
  };
}
