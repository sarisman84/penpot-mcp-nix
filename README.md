[![M8ven Score](https://m8ven.ai/badge/mcp/sarisman84-penpot-mcp-nix-9vm3f4?v=a0384b1e1badc9ed33ad1aba33eb3e4a)](https://m8ven.ai/mcp/sarisman84-penpot-mcp-nix-9vm3f4?s=readme)

# Nixpot - Penpot mcp for Nix & NixOS

Run [Penpot’s official MCP server and plugin](https://github.com/penpot/penpot/tree/develop/mcp) on `x86_64-linux`. This personal Nix package builds both parts ahead of time. You don’t need `npx`, `pnpm`, or a writable source checkout to start it.

```sh
nix run github:sarisman84/penpot-mcp-nix
```

This release packages `@penpot/mcp` **2.20.0**. Use it with the matching Penpot version.

1. Leave the command running. In a Penpot design file, open **Plugins** and load `http://127.0.0.1:4400/manifest.json` as a development plugin.
2. Open the plugin, click **Connect MCP Server**, and keep its window open. Allow local network access if your browser prompts you.
3. Configure your MCP client to use **Streamable HTTP** at `http://localhost:4401/mcp`. The plugin connects to the server over WebSocket on port `4402`.

Press `Ctrl+C` to stop both servers. If a port is already in use, stop the other local instance before starting this one.

See [installation examples](docs/README.md) for flake inputs, Home Manager, NixOS and classic `nix-build`. For development and tests, see [Contributing](CONTRIBUTING.md).

The [MIT license](LICENSE) covers this packaging. Penpot and its dependencies retain their upstream licenses.
