{
  description = "clay-components";
  inputs = {
    nixpkgs.url =
      "github:nixos/nixpkgs/f898cbfddfab52593da301a397a17d0af801bbc";
    flake-utils.url =
      "github:numtide/flake-utils/11707dc2f618dd54ca8739b309ec4fc024de578b";
  };
  outputs = { ... }@inputs:
    inputs.flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import inputs.nixpkgs {
          inherit system;
          overlays = [ ];
        };
        cross-pkgs = pkgs.pkgsCross.mingwW64;
        deps = import ./deps.nix { inherit pkgs; };
        build-deps =
          [ pkgs.emscripten pkgs.nodejs pkgs.cmake pkgs.python3 pkgs.ninja ];
      in {
        formatter = pkgs.nixfmt-classic;
        devShells.default = cross-pkgs.mkShell {
          nativeBuildInputs =
            [ pkgs.just pkgs.pkg-config pkgs.clang-tools pkgs.live-server ]
            ++ build-deps;
          buildInputs = [ cross-pkgs.windows.pthreads ];
          shellHook = "zsh";
        };
        packages.default = pkgs.stdenv.mkDerivation {
          name = "clay-components";
          src = ./.;
          nativeBuildInputs = build-deps;
          configurePhase =
            "true"; # this is to prevent cmake from running automatically
          buildPhase = ''
            export EM_CACHE="$(pwd)/.emcache"
            mkdir -p $EM_CACHE
            ${deps.setup_script}
            mkdir -p $out/bin
            mkdir -p build/web
            emcmake cmake -S . -B build/web -DCMAKE_BUILD_TYPE=Release
            cmake --build ./build/web
          '';
          installPhase = ''
            mkdir -p $out/bin
            cp build/web/clay-components.* $out/bin/
            cp -r public/* $out/bin/
          '';
        };
        apps.setup = inputs.flake-utils.lib.mkApp {
          drv = pkgs.writeShellApplication {
            name = "setup";
            runtimeInputs = [ ];
            text = deps.setup_script;
          };
        };
      });
}
