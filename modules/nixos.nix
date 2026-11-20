{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.programs.penpot-mcp.enable = lib.mkEnableOption "the local Penpot MCP launcher";
  config = lib.mkIf config.programs.penpot-mcp.enable {
    environment.systemPackages = [ (pkgs.callPackage ../package.nix { }) ];
  };
}
