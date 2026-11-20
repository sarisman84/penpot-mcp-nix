# Contributing

Run `nix build` and `nix flake check` on `x86_64-linux`. The smoke test starts a local instance on ports `14400`–`14403`, reads the plugin manifest and script, and initializes an MCP client over HTTP.

To update Penpot, change the npm version and integrity in `package.nix`, pin the corresponding upstream workspace lockfile, then refresh the `pnpmDeps.hash` from the Nix hash-mismatch diagnostic. Update the version in the README and test the plugin in a matching Penpot design file.
