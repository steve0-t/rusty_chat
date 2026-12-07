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
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin"];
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
      in {
        name = system;
        value.default = pkgs.mkShell {
          packages = with pkgs;
            [
              cargo
              rustc
              rustup
              rustfmt
              openssl
              pkg-config
              websocat
              surrealdb.packages.${system}.default
              mkcert
              clippy
            ]
            ++ (
              if system == "x86_64-linux"
              then [pkgs-unstable.surrealist]
              else []
            );
        };
      })
      systems);
    # END AI-GENERATED
  };
}
