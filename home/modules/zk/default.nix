{
  config,
  inputs,
  lib,
  ...
}:

let
  cfg = config.zk;
in
{
  imports = [ inputs.zk-anki.homeManagerModules.default ];

  options.zk = {
    enable = lib.mkEnableOption "zettelkasten";
    path = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.zk";
    };
    anki.enable = lib.mkOption {
      default = false;
      type = lib.types.bool;
    };
  };

  config = lib.mkIf cfg.enable {
    home.sessionVariables.ZK_PATH = cfg.path;

    programs.zk = {
      enable = true;
      vaultPath = cfg.path;
    };

    programs.zk-anki.enable = cfg.anki.enable;
  };
}
