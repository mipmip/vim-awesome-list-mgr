# Design: nix-gate-verified

Verification-only change. The flake from the bootstrap commit already
provides packages/checks/apps/devShells for the four systems; this change
records the commands and their observed results:

- `nix flake show --all-systems`: packages, checks, apps, devShells for
  x86_64-linux, aarch64-linux, x86_64-darwin, aarch64-darwin.
- `nix build .#default`: vimplugin-awesome-nvim-0.1.0-alpha builds; the
  buildVimPlugin require check passes (it failed before epic
  vim-awesome-list-mgr-plvv removed the Vimscript scaffold).
- `nix develop`: dev shell provides nvim 0.12, stylua, lua-language-server,
  git, jj, curl, python3, luacov; shellHook sets AWESOME_DEV_PATH and
  isolated XDG dirs under .dev/.
- `nix flake check`: format, package and tests checks pass, including the
  coverage gate (>= 70% overall, >= 80% lua/awesome/core/).
- Red-gate proof: a temporary formatted test with `MiniTest.expect.equality(1, 2)`
  makes `checks.x86_64-linux.tests` fail; removing it restores green.
