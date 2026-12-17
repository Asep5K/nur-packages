{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.foot;
  footModuleDir = "${pkgs.path}/nixos/modules/programs/foot";
in
{
  options.programs.foot = {
    enableBashIntegration = lib.mkEnableOption "foot bash integration" // {
      default = true;
    };
    enableFishIntegration = lib.mkEnableOption "foot fish integration" // {
      default = true;
    };
    enableZshIntegration = lib.mkEnableOption "foot zsh integration" // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    programs.bash.initExtra = lib.mkIf cfg.enableBashIntegration ". ${footModuleDir}/bashrc # enable shell integration for foot terminal";

    programs.fish.interactiveShellInit = lib.mkIf cfg.enableFishIntegration "source ${footModuleDir}/config.fish # enable shell integration for foot terminal";

    programs.zsh.initContent = lib.mkIf cfg.enableZshIntegration ". ${footModuleDir}/zshrc # enable shell integration for foot terminal";
  };
}
