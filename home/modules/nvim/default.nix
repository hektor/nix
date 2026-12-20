{
  inputs,
  pkgs,
  lib,
  config,
  ...
}:

let
  themes = import "${inputs.nvim}/themes.nix" pkgs;
  plugins = themes.${config.nvim.settings.colorscheme};
in
{
  imports = [ inputs.nvim.homeModules.default ];

  config = lib.mkMerge [
    {
      nvim.settings = {
        github = config.git.github.enable;
        gitlab = config.git.gitlab.enable;
        languages = {
          docker = lib.mkDefault config.docker.enable;
          go = lib.mkDefault config.go.enable;
          helm = lib.mkDefault config.k8s.helm.enable;
          openscad = lib.mkDefault config.modules."3d".modeling.openscad.enable;
          typescript = lib.mkDefault config.nodejs.enable;
        };
      };
    }

    (lib.mkIf config.nvim.enable {
      home = {
        sessionVariables = {
          EDITOR = "nvim";
          SUDO_EDITOR = "nvim";
          SYSTEMD_EDITOR = "nvim";

          PAGER = "nvimpager";
          MANWIDTH = "80";
        };
        packages = [ pkgs.nvimpager ];
      };

      xdg.configFile."nvimpager/init.lua".text = ''
        vim.opt.clipboard = "unnamedplus"
        vim.opt.background = "dark"
        vim.g.zenwritten_compat = 1
        ${lib.concatMapStringsSep "\n" (plugin: ''vim.opt.runtimepath:append("${plugin}")'') plugins}
        vim.cmd.colorscheme("${config.nvim.settings.colorscheme}")
      '';
    })
  ];
}
