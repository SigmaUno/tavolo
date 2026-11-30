{
  runCommand,
  writeText,
  desktop-file-utils,
  glibc,
  jq,
  postgresql_18,
  tavolo,
}:

let
  initialize = writeText "tavolo-mcp-initialize.json" ''
    {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}
  '';
in
runCommand "tavolo-nix-runtime-check"
  {
    nativeBuildInputs = [
      desktop-file-utils
      jq
    ];
  }
  ''
    # Exercise the real Tavolo executable without a display or a database.
    env -u DISPLAY -u WAYLAND_DISPLAY \
      ${tavolo}/bin/tavolo --mcp-bridge "$TMPDIR/unused.sock" < ${initialize} \
      | jq -e '.result.serverInfo.name == "tavolo" and .result.serverInfo.version == "${tavolo.version}"'

    for binary in ${tavolo}/bin/.tavolo-wrapped ${tavolo}/libexec/tavolo/*; do
      ${glibc.bin}/bin/ldd "$binary" > dependencies.txt
      if grep -q 'not found' dependencies.txt; then
        cat dependencies.txt
        exit 1
      fi
    done

    ${tavolo}/libexec/tavolo/postgres-language-server --version
    ${tavolo}/libexec/tavolo/sqls -version
    for tool in pg_dump pg_restore psql; do
      ${postgresql_18}/bin/"$tool" --version
    done

    desktop-file-validate ${tavolo}/share/applications/tavolo.desktop
    test -s ${tavolo}/share/icons/hicolor/1024x1024/apps/tavolo.png
    test -s ${tavolo}/share/icons/hicolor/scalable/apps/tavolo.svg
    touch "$out"
  ''
