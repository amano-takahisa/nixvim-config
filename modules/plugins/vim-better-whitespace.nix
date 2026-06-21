{ pkgs, ... }:

{
  config = {
    extraPlugins = [
      pkgs.vimPlugins.vim-better-whitespace
    ];
  };
}
