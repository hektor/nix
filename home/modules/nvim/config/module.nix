inputs:
{
  config,
  lib,
  options,
  pkgs,
  wlib,
  ...
}:

let
  themes = import ./themes.nix pkgs;
  neovimPlugins = lib.genAttrs [
    "atlas-nvim"
    "beancount-nvim"
    "shipwright-nvim"
    "tailwind-fold-nvim"
  ] (name: config.nvim-lib.mkPlugin name inputs."plugins-${name}");
  languages = import ./languages.nix {
    inherit pkgs neovimPlugins;
    inherit (config.settings) typescriptServer;
  };
in
{
  imports = [ wlib.wrapperModules.neovim ];

  options = {
    settings = {
      colorscheme = lib.mkOption {
        default = "zenwritten";
        type = lib.types.enum (lib.attrNames themes);
      };
      typescriptServer = lib.mkOption {
        default = "ts_ls";
        type = lib.types.enum [
          "ts_ls"
          "vtsls"
        ];
      };
      github = lib.mkOption {
        default = false;
        type = lib.types.bool;
      };
      gitlab = lib.mkOption {
        default = false;
        type = lib.types.bool;
      };
      languages = lib.mapAttrs (
        _: language:
        lib.mkOption {
          default = language.enable;
          type = lib.types.bool;
        }
      ) languages;
    };
  };

  config = {
    settings = {
      config_directory = ./.;
      aliases = [ "vim" ];
    };

    hosts = {
      node.nvim-host.enable = false;
      python3.nvim-host.enable = false;
      ruby.nvim-host.enable = false;
    };

    specMods = _: {
      options.runtimePkgs = options.runtimePkgs;
    };
    runtimePkgs = config.specCollect (acc: spec: acc ++ (spec.runtimePkgs or [ ])) [ ];

    specs = {
      general = {
        data =
          with pkgs.vimPlugins;
          [
            vim-sandwich
            context_filetype-vim
            vim-snippets
            unicode-vim
            quarto-nvim
            vimtex
            wiki-vim
            vim-pandoc
            vim-pandoc-syntax
            # TODO: ferrine/md-img-paste.vim
            # TODO: supercollider/scvim
            # TODO: tidalcycles/vim-tidal
            vim-glsl
            # TODO: timtro/glslView-nvim
            jupytext-nvim
            ## paq
            eyeliner-nvim
            fzf-lua
            nvim-lspconfig
            SchemaStore-nvim
            nvim-lint
            conform-nvim
            luasnip
            cmp_luasnip
            nvim-cmp
            cmp-nvim-lsp
            cmp-buffer
            cmp-path
            plenary-nvim
            nui-nvim
            trouble-nvim
            lush-nvim
            neovimPlugins.shipwright-nvim
            nvim-treesitter.withAllGrammars
            nvim-treesitter-textobjects
            nvim-ts-context-commentstring
            treesj
            sniprun
            gitsigns-nvim
            neovimPlugins.atlas-nvim
            nvim-highlight-colors
            auto-session
            nvim-dbee
            image-nvim
            neovimPlugins.beancount-nvim
            codecompanion-nvim
            kitty-scrollback-nvim
            fidget-nvim
            claudecode-nvim
            snacks-nvim
          ]
          ++ themes.${config.settings.colorscheme};
        runtimePkgs = with pkgs; [
          nodejs_24
          curl # → plenary-nvim
          delta
          editorconfig-checker
          fd
          gawk
          inotify-tools
          prettier
          prettierd
          tree-sitter
        ];
      };
      github = {
        enable = config.settings.github;
        data = null;
        runtimePkgs = [ pkgs.gh ];
      };
    }
    // lib.mapAttrs' (
      name: language:
      lib.nameValuePair "language-${name}" {
        enable = config.settings.languages.${name} or false;
        data = language.plugins or [ ];
        runtimePkgs = language.packages;
      }
    ) languages;
  };
}
