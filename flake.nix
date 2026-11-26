{
  description = "awesome.nvim: manage awesome-list repositories from Neovim";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});

      src = nixpkgs.lib.cleanSourceWith {
        src = self;
        filter =
          path: type:
          let
            base = baseNameOf path;
          in
          !(builtins.elem base [
            ".dev"
            ".jj"
            "result"
            "luacov.stats.out"
            "luacov.report.out"
          ]);
      };

      plugin =
        pkgs:
        pkgs.vimUtils.buildVimPlugin {
          pname = "awesome-nvim";
          version = nixpkgs.lib.removeSuffix "\n" (builtins.readFile ./VERSION);
          inherit src;
        };

      testTools = pkgs: [
        pkgs.neovim-unwrapped
        pkgs.git
        pkgs.jujutsu
        pkgs.curl
        pkgs.python3
        pkgs.luajitPackages.luacov
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.gawk
      ];

      testEnv = pkgs: ''
        export MINI_PATH="${pkgs.vimPlugins.mini-nvim}"
        export LUA_PATH="${pkgs.luajitPackages.luacov}/share/lua/5.1/?.lua;${pkgs.luajitPackages.luacov}/share/lua/5.1/?/init.lua;;"
        export LUA_CPATH="${pkgs.luajitPackages.luafilesystem}/lib/lua/5.1/?.so;;"
      '';

      devNvim =
        system: pkgs:
        nixvim.legacyPackages.${system}.makeNixvimWithModule {
          inherit pkgs;
          module = {
            extraPlugins = [ pkgs.vimPlugins.mini-nvim ];

            extraConfigLua = ''
              local dev = vim.fn.getenv("AWESOME_DEV_PATH")
              if dev ~= vim.NIL and dev ~= "" then
                vim.opt.runtimepath:prepend(dev)
              else
                vim.opt.runtimepath:prepend("${plugin pkgs}")
              end

              vim.g.mapleader = " "

              _G.reload_awesome = function()
                for name, _ in pairs(package.loaded) do
                  if name == "awesome" or name:match("^awesome%.") then
                    package.loaded[name] = nil
                  end
                end
                vim.cmd("runtime! plugin/awesome.lua")
                print("awesome reloaded")
              end

              vim.keymap.set("n", "<leader>rr", reload_awesome, { desc = "Reload awesome" })
              vim.keymap.set("n", "<leader>rt", function()
                vim.cmd("!scripts/test.sh")
              end, { desc = "Run awesome tests" })
            '';

            opts = {
              number = true;
              expandtab = true;
              shiftwidth = 2;
              tabstop = 2;
              signcolumn = "yes";
              termguicolors = true;
            };

            colorschemes.gruvbox.enable = true;
            plugins.lualine.enable = true;
            plugins.web-devicons.enable = true;
          };
        };
    in
    {
      packages = forAllSystems (
        system: pkgs: {
          default = plugin pkgs;
          nvim = devNvim system pkgs;
        }
      );

      apps = forAllSystems (
        system: pkgs: {
          default = {
            type = "app";
            program = "${devNvim system pkgs}/bin/nvim";
          };
        }
      );

      checks = forAllSystems (
        system: pkgs: {
          package = plugin pkgs;

          format = pkgs.runCommand "awesome-format" { nativeBuildInputs = [ pkgs.stylua ]; } ''
            cd ${src}
            stylua --check lua tests plugin
            touch $out
          '';

          tests =
            pkgs.runCommand "awesome-tests"
              {
                nativeBuildInputs = testTools pkgs;
              }
              ''
                cp -r ${src} source
                chmod -R u+w source
                cd source
                export HOME="$TMPDIR/home"
                mkdir -p "$HOME"
                ${testEnv pkgs}
                bash scripts/test.sh --coverage
                bash scripts/coverage-gate.sh
                mkdir -p $out
                cp luacov.report.out $out/
              '';
        }
      );

      devShells = forAllSystems (
        system: pkgs: {
          default = pkgs.mkShell {
            packages = [
              (devNvim system pkgs)
              pkgs.stylua
              pkgs.lua-language-server
            ]
            ++ testTools pkgs;

            shellHook = ''
              ${testEnv pkgs}
              export AWESOME_DEV_PATH="$PWD"
              export XDG_CONFIG_HOME="$PWD/.dev/config"
              export XDG_DATA_HOME="$PWD/.dev/share"
              export XDG_STATE_HOME="$PWD/.dev/state"
              export XDG_CACHE_HOME="$PWD/.dev/cache"
              mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME"
              echo "awesome.nvim dev shell: nvim (isolated), scripts/test.sh, <Space>rr reload"
            '';
          };
        }
      );

      formatter = forAllSystems (system: pkgs: pkgs.nixfmt-rfc-style);
    };
}
