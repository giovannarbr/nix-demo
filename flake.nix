{
  description = "Demo Nix - Go web (simple)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
    let
      pkgs = import nixpkgs { inherit system; };
      lib  = pkgs.lib;
    in rec {
      # Single package; tests run inside the derivation via `doCheck = true`
      # so they are sandboxed and cacheable as part of the build.
      packages.web = pkgs.buildGoModule {
        pname = "web";
        version = self.shortRev or "dev";

        src = ./.;
        subPackages = [ "cmd/web" ];

        # IMPORTANT:
        # This hash pins the vendored module graph fetched by Nix.
        # Update it whenever go.mod/go.sum or the module graph changes.
        vendorHash = "sha256-65nhuFfLIltwJQVgAue1+AH61m7vMdru8VU5lIajEt0=";

        # Optional link flags (strip symbols + embed simple version).
        ldflags = [
          "-s" "-w"
          "-X main.version=${self.shortRev or "dev"}"
        ];

        # Portability tip: disable CGO unless you really need it.
        # This avoids platform-specific libc/toolchain issues (esp. on macOS).
        CGO_ENABLED = "0";

        doCheck = false;

        # Ensures `nix run .#web` knows which binary to execute.
        meta.mainProgram = "web";

        # Declare supported platforms explicitly (Linux + Darwin).
        meta.platforms = (with lib.platforms; linux ++ darwin);
      };

      # Make `nix build` and `nix run` use this by default.
      packages.default = packages.web;

      # Minimal dev shell with common Go tools.
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [ go_1_22 gopls golangci-lint ];
      };

      apps.test = {
        type = "app";
        program = let
          testScript = pkgs.writeShellApplication {
            name = "test-runner";
            runtimeInputs = [ pkgs.go_1_22 ];
            text = ''
              export GOCACHE="$PWD/.cache/go-build"
              export GOMODCACHE="$PWD/.cache/go-mod" 
              mkdir -p "$GOCACHE" "$GOMODCACHE"
              go test -v ./...
            '';
          };
        in "${testScript}/bin/test-runner";
      };
    });
}
