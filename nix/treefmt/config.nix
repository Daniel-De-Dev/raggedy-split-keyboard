{
  projectRootFile = "flake.nix";

  settings.global.excludes = [
    "*.lock"
    "export-esp.sh"
  ];

  programs.rustfmt.enable = true;
  programs.taplo.enable = true;

  # Nix
  programs.nixfmt = {
    enable = true;
    includes = [
      "*.nix"
    ];
  };

  # Markdown
  programs.mdformat = {
    enable = true;
    includes = [ "*.md" ];

    settings = {
      wrap = 80;
    };
  };
}
