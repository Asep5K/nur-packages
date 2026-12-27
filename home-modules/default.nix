rec {
  foot = ./foot;
  underterm = ./underterm;

  default = {
    imports = [
      foot
      underterm
    ];
  };
}
