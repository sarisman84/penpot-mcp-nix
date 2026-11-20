{
  lib,
  stdenvNoCC,
  fetchurl,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_10,
  nodejs_22,
  darkhttpd,
  bash,
  replaceVars,
}:
let
  version = "2.15.4";
  src = fetchurl {
    url = "https://registry.npmjs.org/@penpot/mcp/-/mcp-${version}.tgz";
    hash = "sha512-BjqqLNGd4diFgBNOkEofDlDavCHptsNthH88ANy/69LrSAuoeg08DJgfqZMrjnyIsrbI7Sc2MDJPVLzCQbpdoQ==";
  };
  # npm pack omits pnpm-lock.yaml; restore it from the matching Penpot release.
  lockfile = fetchurl {
    url = "https://raw.githubusercontent.com/penpot/penpot/d49fa51fefc2faaafa69bd46ec273ba48d682731/mcp/pnpm-lock.yaml";
    hash = "sha256-XE2BqbS2omefX77A1dxjBiYVNtrzZcbLZYvDzG3HjhA=";
  };
  postPatch = ''
    cp ${lockfile} pnpm-lock.yaml
  '';
in
stdenvNoCC.mkDerivation (final: {
  pname = "penpot-mcp";
  inherit version src;
  postPatch = postPatch + ''
    # Upstream's HTTP server respects SERVER_HOST but its websocket binds all interfaces.
    substituteInPlace packages/server/src/PluginBridge.ts \
      --replace-fail 'new WebSocketServer({ port: port })' 'new WebSocketServer({ port: port, host: process.env.PENPOT_MCP_SERVER_HOST ?? "localhost" })'
  '';
  strictDeps = true;
  pnpmDeps = fetchPnpmDeps {
    inherit (final) pname version src;
    inherit postPatch;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-A0HyyGAjSsrjet6TYcPdm2YcEB9HQT8SoSiVYFAsBfA=";
  };
  nativeBuildInputs = [
    nodejs_22
    pnpm_10
    pnpmConfigHook
  ];
  buildPhase = ''
    runHook preBuild
    pnpm -r run build
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    root="$out/lib/penpot-mcp"
    mkdir -p "$out/bin" "$out/share" "$root/packages/server"
    cp -r packages/plugin/dist "$out/share/penpot-mcp-plugin"
    rm -rf node_modules packages/*/node_modules
    pnpm --filter mcp-server install --prod --offline --frozen-lockfile --ignore-scripts
    cp -a node_modules "$root/"
    cp -a packages/server/{package.json,dist,data,node_modules} "$root/packages/server/"
    install -m755 ${
      replaceVars ./launcher.sh {
        inherit bash darkhttpd;
        node = nodejs_22;
      }
    } "$out/bin/penpot-mcp"
    substituteInPlace "$out/bin/penpot-mcp" --replace-fail PACKAGE_ROOT "$out"
    runHook postInstall
  '';
  meta = {
    description = "Local MCP server and browser plugin for Penpot";
    homepage = "https://github.com/penpot/penpot/tree/develop/mcp";
    license = [
      lib.licenses.mpl20
      lib.licenses.mit
    ];
    maintainers = [
      {
        github = "sarisman84";
        name = "sarisman84";
      }
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "penpot-mcp";
  };
})
