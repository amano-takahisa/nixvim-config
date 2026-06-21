{ lib, pkgs, ... }:

let
  # Helper function to import all .nix files in a directory
  importNixFiles = dir:
    let
      dirPath = ./. + "/${dir}";
      files = builtins.readDir dirPath;
      nixFiles = lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".nix" name) files;
    in
    map (name: dirPath + "/${name}") (builtins.attrNames nixFiles);
in
{
  imports =
    # Import all config files
    (importNixFiles "config") ++
    # import all color schemes
    (importNixFiles "colorschemes") ++
    # Import all plugin files
    (importNixFiles "plugins");

  config = {
    # Provide the locally-built PlantUML LSP to lsp-servers.nix as a module arg.
    # See ADR-0003 (nixos-config): this tool now lives alongside the nixvim config.
    _module.args.plantumlLsp = pkgs.callPackage ../pkgs/plantuml-lsp { };

    # Editor-infrastructure tools bundled into the wrapped Neovim so the
    # standalone `nix run` works on a bare Nix machine. Language toolchains
    # (rustc, node, python, ...) are intentionally NOT bundled and are expected
    # from the host project. See ADR-0002 (nixos-config).
    extraPackages = with pkgs; [
      ripgrep # telescope live_grep / grep
      fd # telescope find_files
      fzf # fuzzy finder backend
      git # gitsigns / gin / fugitive-style workflows
      lazygit # lazygit.nvim
      plantuml # plantuml-lsp --exec-path
    ];
  };
}
