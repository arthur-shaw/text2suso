{
  description = "Flake providing the R package susometa from GitHub with dependencies";

  inputs = {
    # You can use the same pinned nixpkgs version that Devbox uses
    nixpkgs.url = "github:NixOS/nixpkgs/35f590344ff791e6b1d6d6b8f3523467c9217caf?narHash=sha256-OwM1sFustLHx%2BxmTymhucZuNhtq98fHIbfO8Swm5L8A%3D";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        packages = {
          # Main package definition
          susometa = pkgs.rPackages.buildRPackage {
            name = "susometa";

            src = pkgs.fetchFromGitHub {
              owner = "lsms-worldbank";
              repo = "susometa";
              rev = "f1d27a178e57832481485c6d3b5947de6aff6a98";
              sha256 = "sha256-nCjwK9ESbMyNhun0DJszZOMg186XsNxmCaDs7I6Mhrw=";
            };

            # Runtime and build-time dependencies (from DESCRIPTION Imports)
            propagatedBuildInputs = with pkgs.rPackages; [
              cli
              dplyr
              fs
              labelled
              purrr
              readxl
              rlang
              stringr
              tibble
              tidyjson
              tidyr
            ];

          };

          # Optionally, export a default package so you can reference it as just "path:./flakes/susometa"
          default = self.packages.${system}.susometa;
        };
      });
}
