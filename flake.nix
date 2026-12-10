{
  description = "A Nix-flake-based Hugo blog development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
    git-hooks.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      git-hooks,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        checks = {
          pre-commit-check = git-hooks.lib.${system}.run {
            src = ./.;
            hooks = {
              nixfmt = {
                enable = true;
                settings.width = 100;
              };
              typos = {
                enable = true; # Source code spell checker
                settings = {
                  write = true; # Automatically fix typos
                  configPath = "./.typos.toml";
                };
              };
              prettier = {
                enable = true; # Markdown & TS formatter
                settings = {
                  write = true; # Automatically format files
                  configPath = "./.prettierrc.yaml";
                };
              };
            };
          };
        };

        devShells.default = pkgs.mkShell {
          packages =
            with pkgs;
            [
              # Python development
              python3
              virtualenv

              # Hugo blog
              hugo
              dart-sass # the DoIt theme compiles SCSS with Dart Sass
              nodejs

              # Nix-related
              alejandra
              deadnix
              statix
              # spell checker
              typos
              # code formatter
              prettier
            ]
            ++ (with pkgs.python3Packages; [
              pip
              pyyaml
            ]);

          shellHook = ''
            ${pkgs.python3}/bin/python --version
            ${self.checks.${system}.pre-commit-check.shellHook}
          '';
        };
      }
    );
}
