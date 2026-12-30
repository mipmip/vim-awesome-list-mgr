# Tasks: nix-gate-verified

- [x] `nix flake show --all-systems` lists all four systems for packages/checks/apps/devShells
- [x] `nix build .#default` passes the require check
- [x] `nix develop` provides the toolchain and isolated XDG dirs
- [x] `nix flake check` passes (format, package, tests, coverage gate)
- [x] Deliberately failing test fails `checks.x86_64-linux.tests`; removing it restores green (verified once, not committed)
