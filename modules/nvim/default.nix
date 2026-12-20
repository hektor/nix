{
  inputs,
  lib,
  config,
  ...
}:

{
  config.nixpkgs.allowedUnfree = lib.mkIf (lib.any (user: user.nvim.enable) (
    lib.attrValues config.home-manager.users
  )) (import "${inputs.nvim}/unfree.nix");
}
