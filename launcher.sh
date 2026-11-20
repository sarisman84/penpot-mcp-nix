#!@bash@/bin/bash
set -eu
cd PACKAGE_ROOT/lib/penpot-mcp/packages/server
case "${1:-}" in
  --help|-h) exec @node@/bin/node dist/index.js --help ;;
esac

pids=()
cleanup() {
  kill "${pids[@]}" 2>/dev/null || true
  wait || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
@darkhttpd@/bin/darkhttpd PACKAGE_ROOT/share/penpot-mcp-plugin --addr 127.0.0.1 \
  --port "${PENPOT_MCP_PLUGIN_PORT:-4400}" --no-listing \
  --header 'Access-Control-Allow-Origin: *' &
pids+=("$!")
@node@/bin/node dist/index.js "$@" &
pids+=("$!")
wait -n
