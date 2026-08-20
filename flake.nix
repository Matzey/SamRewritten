{
  description = "Dev shell with OpenSSL available via pkg-config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
  in {
    devShells.${system}.default = pkgs.mkShell {
      buildInputs = with pkgs; [
        openssl
        glib
        gtk4
        pkg-config
        wrapGAppsHook
      ];

      PKG_CONFIG_PATH = pkgs.lib.makeSearchPath "lib/pkgconfig" [
        pkgs.openssl
        pkgs.glib
        pkgs.gtk4
      ];

      shellHook = ''
        SCHEMA_DIR=$PWD/schemas

        if [ -d "$SCHEMA_DIR" ]; then
          echo "Compiling GSettings schemas..."
          glib-compile-schemas "$SCHEMA_DIR"
          export GSETTINGS_SCHEMA_DIR="$SCHEMA_DIR"
        fi

        export XDG_DATA_DIRS=${pkgs.glib.getSchemaPath pkgs.glib}:$XDG_DATA_DIRS
        export GSETTINGS_SCHEMA_DIR=$PWD/assets
      '';
    };
  };
}
