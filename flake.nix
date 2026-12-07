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
        # SurrealDB's Cargo config names a cross linker. Use Nix's native compiler
        # for both the dependency artifacts and the final build on ARM64 Linux.
        nativeLinker = { CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER = "cc"; };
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
              (if system == "aarch64-linux"
              then surreal.overrideAttrs (old: nativeLinker // {
                cargoArtifacts = old.cargoArtifacts.overrideAttrs (_: nativeLinker);
              })
              else surreal)
            mkcert
            clippy
          ];
        };
      })
      systems);
    # END AI-GENERATED
  };
}
