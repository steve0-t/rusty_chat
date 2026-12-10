{
  description = "Chat app env";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";

    surrealdb = {
      url = "github:surrealdb/surrealdb";
      flake = true;
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    surrealdb,
    ...
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
  in {
    # BEGIN AI-GENERATED
    devShells = builtins.listToAttrs (map (system: let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        pkgs-unstable = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };

        surreal = surrealdb.packages.${system}.default;

        # Upstream's ARM64 Linux build enables only in-memory storage and names
        # a cross linker. Enable RocksDB and use the native linker in both builds.

        enableRocksDb =
          builtins.replaceStrings
          ["--features=surrealdb-server/storage-mem"]
          ["--features=surrealdb-server/storage-mem,surrealdb-server/storage-rocksdb"];

        armSurrealAttrs = old: {
          CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER = "cc";
          buildPhase = enableRocksDb old.buildPhase;
          checkPhase = enableRocksDb old.checkPhase;
          nativeBuildInputs =
            old.nativeBuildInputs
            ++ [
              surrealdb.inputs.nixpkgs.legacyPackages.${system}.rustPlatform.bindgenHook
            ];
        };
      in {
        name = system;
        value.default = pkgs.mkShell {
          packages = with pkgs; [
            libgcc
            cargo
            rustc
            rustup
            rustfmt
            openssl
            pkg-config
            websocat
            (
              if system == "aarch64-linux"
              then
                surreal.overrideAttrs (old:
                  armSurrealAttrs old
                  // {
                    cargoArtifacts = old.cargoArtifacts.overrideAttrs armSurrealAttrs;
                  })
              else surreal
            )
            mkcert
            clippy
          ];
        };
      })
      systems);
    # END AI-GENERATED
  };
}
