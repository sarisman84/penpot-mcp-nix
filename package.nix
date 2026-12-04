{
  lib,
  stdenvNoCC,
  fetchurl,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  nodejs_22,
  darkhttpd,
  bash,
  replaceVars,
}:
let
  version = "2.19.1";
  src = fetchurl {
    url = "https://registry.npmjs.org/@penpot/mcp/-/mcp-${version}.tgz";
    hash = "sha512-pLgLfUjgaiR/NXAMe8TMYztyVHaZW7ysFhAAr26PZVXtFrsGOoSY5rm3hM3y0JCD1HHhNEXzQMio9oCNB/ej6Q==";
  };
  # npm pack ships the lockfile as pnpm-lock.dist.yaml; pnpm expects pnpm-lock.yaml.
  # Shipping it in the tarball keeps the lockfile in lockstep with the release.
  postPatch = ''
    cp pnpm-lock.dist.yaml pnpm-lock.yaml
    # pnpm 12 reads storeDir from pnpm-workspace.yaml and lets it override the
    # store-dir set by nixpkgs' pnpm hooks; drop it so deps land in the nix store.
    sed -i '/^storeDir:/d' pnpm-workspace.yaml
  '';
in
stdenvNoCC.mkDerivation (final: {
  pname = "penpot-mcp";
  inherit version src postPatch;
  strictDeps = true;
  pnpmDeps = fetchPnpmDeps {
    inherit (final) pname version src;
    inherit postPatch;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    # pnpm 12 keeps the registry metadata its supply-chain policy check needs
    # in the cache dir (default $HOME/.cache/pnpm), which nixpkgs' fetcher
    # does not archive. Point it into the store dir so it ships with the store.
    prePnpmInstall = ''
      pnpm config set cache-dir "$storePath/cache"
    '';
    hash = "sha256-LBu4mgqXWxos1Qmb5gdqsPHQ5GjLxdefbTZQogguS50=";
  };
  nativeBuildInputs = [
    nodejs_22
    pnpm_12
    pnpmConfigHook
  ];
  # pnpmConfigHook runs this before its offline `pnpm install`.
  prePnpmInstall = ''
    pnpm config set cache-dir "$STORE_PATH/cache"
  '';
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
