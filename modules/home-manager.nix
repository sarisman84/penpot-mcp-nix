{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.programs.penpot-mcp.enable = lib.mkEnableOption "the local Penpot MCP launcher";
  config = lib.mkIf config.programs.penpot-mcp.enable {
    home.packages = [ (pkgs.callPackage ../package.nix { }) ];
  };
}
