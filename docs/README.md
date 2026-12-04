# Install Penpot MCP

The examples install the `penpot-mcp` command. Run it in a terminal when you need it, then [connect Penpot and your MCP client](../README.md).

## Flakes

Add this input to your existing `flake.nix`:

```nix
inputs.penpot-mcp = {
  url = "github:sarisman84/penpot-mcp-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

In your flake’s `outputs = inputs@{ ... }: ...`, choose the module for the scope you want:

```nix
# In nixpkgs.lib.nixosSystem { ... }, for all users:
modules = [ ./configuration.nix inputs.penpot-mcp.nixosModules.default
  { programs.penpot-mcp.enable = true; }
];
```

```nix
# In home-manager.lib.homeManagerConfiguration { ... }, for one user:
modules = [ ./home.nix inputs.penpot-mcp.homeManagerModules.default
  { programs.penpot-mcp.enable = true; }
];
```

With Home Manager inside NixOS, add the Home Manager module to `home-manager.sharedModules` and set `home-manager.users.<name>.programs.penpot-mcp.enable = true` instead.

If you prefer `home.packages` or `environment.systemPackages`, use `inputs.penpot-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default` directly. The flake also exposes `overlays.default`, which adds `pkgs.penpot-mcp` to the package set that imports it.

## Without flakes

Clone this repository alongside your configuration. Your `<nixpkgs>` must provide `pnpm_12`, `pnpmConfigHook`, `fetchPnpmDeps` (fetcher version 5) and `nodejs_22`. The tested revision is in [`flake.lock`](../flake.lock).

```sh
git clone https://github.com/sarisman84/penpot-mcp-nix.git
nix-build ./penpot-mcp-nix
./result/bin/penpot-mcp
```

For `configuration.nix`:

```nix
{ ... }: {
  imports = [ ./penpot-mcp-nix/modules/nixos.nix ];
  programs.penpot-mcp.enable = true;
}
```

For `home.nix`, use the same option and import `./penpot-mcp-nix/modules/home-manager.nix`. To install just the derivation without a module, add `(pkgs.callPackage ./penpot-mcp-nix/package.nix {})` to your package list.
