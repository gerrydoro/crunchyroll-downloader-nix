{
  description = "Crunchyroll Downloader - Download anime from Crunchyroll";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Go version - use 1.26 (closest available to go.mod's 1.25)
        go = pkgs.go_1_26;

        # Build the Go module
        crunchyroll-downloader = pkgs.buildGoModule {
          pname = "crunchyroll-downloader";
          version = "0.0.1";

          src = self;

          # Module path from go.mod
          modSha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

          # Sub-packages to build (main package)
          subPackages = [ "." ];

          # Go build flags
          goBuildFlags = [ "-ldflags=-s -w" ];

          # Runtime dependency: ffmpeg
          nativeBuildInputs = [ pkgs.ffmpeg ];

          # Vendor hash (computed from go.mod/go.sum)
          vendorHash = "sha256-lNWzylzk/VT3/vpSlsxCnVCmUY24dn9zdOp+8TFo0yE=";

          # Allow non-Linux builds (this is a CLI tool)
          meta = with pkgs.lib; {
            description = "Downloads anime from Crunchyroll and outputs them in a MKV file";
            homepage = "https://github.com/CuteTenshii/crunchyroll-downloader";
            license = licenses.mit;
            maintainers = with maintainers; [ ];
            platforms = platforms.all;
          };
        };

        # Dev shell with standard Go development tools
        devShell = pkgs.mkShell {
          name = "crunchyroll-downloader-dev";
          buildInputs = with pkgs; [
            go
            ffmpeg
            golangci-lint
            go-tools
            delve
          ];

          shellHook = ''
            export GOFLAGS="-mod=mod"
            echo "Crunchyroll Downloader development shell"
            echo "Run 'go build .' to build the binary"
            echo "Run 'go test ./...' to run tests"
            echo "Run 'golangci-lint run' to lint"
            echo "Run 'staticcheck ./...' for static analysis"
          '';
        };

      in
      {
        packages = {
          default = crunchyroll-downloader;
          crunchyroll-downloader = crunchyroll-downloader;
        };

        devShells = {
          default = devShell;
        };

        apps = {
          crunchyroll-downloader = {
            type = "app";
            program = "${crunchyroll-downloader}/bin/crunchyroll-downloader";
          };
        };

        checks = {
          build = crunchyroll-downloader;
        };
      }
    );
}
