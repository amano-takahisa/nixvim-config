{ lib, pkgs, ... }:

let
  caseTransformPath = /home/takahisa/ghq/personal/github.com/amano-takahisa/case-transform.nvim;
  caseTransformExists = builtins.pathExists caseTransformPath;
in
{
  config.warnings = lib.optional (!caseTransformExists)
    "case-transform not found. Please run: ghq get git@github.com:amano-takahisa/case-transform.nvim.git";

  config.extraPlugins = lib.mkIf caseTransformExists [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "case-transform.nvim";
      version = "dev";
      src = caseTransformPath;
      postPatch = "rm -rf doc";
      meta.homepage = "https://github.com/amano-takahisa/case-transform.nvim";
    })
  ];

  config.extraConfigLua = lib.mkIf caseTransformExists ''
    require('case-transform').setup({ default_keymaps = true })
  '';
}
