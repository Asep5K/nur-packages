{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.programs.underterm;
  keyValueSettings = {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
  };
  keyValue = pkgs.formats.keyValue keyValueSettings;
in
{
  options.programs.underterm = {
    enable = lib.mkEnableOption "underterm terminal";
    package = lib.mkPackageOption pkgs "underterm" { nullable = true; };

    enableZshIntegration = lib.mkOption {
      type = lib.types.bool;
      default = config.home.shell.enableZshIntegration;
      description = "Whether to enable Zsh integration (OSC 133 prompt marks).";
    };

    settings = lib.mkOption {
      type = keyValue.type;
      default = { };
      description = ''
        Configuration written to
          {file}`$XDG_CONFIG_HOME/underterm/config`. See <https://github.com/tarilka0gg/underterm/blob/master/data/config>
          for a list of available options.
      '';
      example = {
        term = "xterm-256color";
        font = "Iosevka Nerd Font:size=12";
        ligatures = true;
        key = [
          "ctrl+v none"
          "shift+insert paste-selection"
        ];
      };
    };

    colors = lib.mkOption {
      type = keyValue.type;
      default = { };
      description = ''
        Configuration written to
        {file}`$XDG_CONFIG_HOME/underterm/colors` See <https://github.com/tarilka0gg/underterm#settings>.
      '';
      example = {
        palette = [
          "0=#1d1f21"
          "1=#cc6666"
        ];
        background = "#16131a";
        foreground = "#f2ecff";
        cursor-color = "#f2ecff";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optional (cfg.package != null) cfg.package;

    xdg.configFile = {
      "underterm/config" = lib.mkIf (cfg.settings != { }) {
        source = keyValue.generate "underterm-config" cfg.settings;
      };

      "underterm/colors" = lib.mkIf (cfg.colors != { }) {
        source = keyValue.generate "underterm-colors" cfg.colors;
      };
    };

    programs.zsh.initContent = lib.mkIf cfg.enableZshIntegration ''
      if [ "$TERM_PROGRAM" = "underterm" ]; then
          autoload -Uz add-zsh-hook
          __underterm_preexec() { print -n '\e]133;C\e\\' }
          __underterm_precmd() { print -n '\e]133;D\e\\\e]133;A\e\\' }
          add-zsh-hook preexec __underterm_preexec
          add-zsh-hook precmd __underterm_precmd
      fi
    '';
  };
}
