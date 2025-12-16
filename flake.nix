{
  description = "RMK ESP32-S3 Rust dev shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      treefmt = import ./nix/treefmt {
        inherit inputs;
        supportedSystems = [ system ];
      };

      rmkitVersion = "0.0.20-c3679c5";
      rmkit = pkgs.rustPlatform.buildRustPackage {
        pname = "rmkit";
        version = rmkitVersion;

        src = pkgs.fetchFromGitHub {
          owner = "HaoboGu";
          repo = "rmkit";
          rev = "c3679c53ec46050608122dc2af6776fa6f5fb784";
          sha256 = "sha256-iQUr2ZOCn2xGMSipTrTkiobKuKGRYie8O0NhrMEZL0A=";
        };

        cargoHash = "sha256-YHQLRaeIG2kp1NoRB1iZf4xtbNs+mHj0yritIeDLnEA=";
      };
    in
    treefmt
    // {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          # ESP Xtensa toolchain installer/selector
          rustup
          espup

          # RMK doc tools
          rmkit
          flip-link
          cargo-make
          probe-rs-tools

          espflash

          # System libs for flashing/building
          pkg-config
          systemd
        ];

        # Fix for some Rust crates needing libudev
        LD_LIBRARY_PATH = "${pkgs.systemd}/lib";

        shellHook = ''
          set -e

          # Keep installs local to the project directory
          export RUSTUP_HOME="$PWD/.rustup"
          export CARGO_HOME="$PWD/.cargo"
          export PATH="$PATH:$CARGO_HOME/bin"
          export ESPUP_EXPORT_FILE="$PWD/export-esp.sh"

          # Install the Xtensa toolchain for ESP32-S3 if it isn't present yet
          if [ ! -f "$ESPUP_EXPORT_FILE" ]; then
            echo "Installing ESP toolchain..."
            espup install \
            --targets esp32s3 \
            --name esp \
            --stable-version 5.1.0 \
            --export-file "$ESPUP_EXPORT_FILE"
          fi

          # Load the toolchain environment
          . "$ESPUP_EXPORT_FILE"

          echo "ESP32-S3 shell ready"
        '';
      };
    };
}
