{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    wrappers = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plugins-shipwright-nvim = {
      url = "github:rktjmp/shipwright.nvim";
      flake = false;
    };
    plugins-beancount-nvim = {
      url = "github:polarmutex/beancount.nvim";
      flake = false;
    };
    plugins-tailwind-fold-nvim = {
      url = "github:razak17/tailwind-fold.nvim";
      flake = false;
    };
    plugins-atlas-nvim = {
      url = "github:emrearmagan/atlas.nvim";
      flake = false;
    };

  };

  outputs =
    {
      nixpkgs,
      wrappers,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      module = lib.modules.importApply ./module.nix inputs;
    in
    {
      homeModules.default = wrappers.lib.getInstallModule {
        name = "nvim";
        value = [
          module
          { install.optionLocation = [ "nvim" ]; }
        ];
      };

      packages = lib.genAttrs lib.platforms.all (system: {
        default = (wrappers.lib.evalModule module).config.wrap {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) (import ./unfree.nix);
          };
        };
      });
    };
}
