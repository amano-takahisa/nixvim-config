{ ... }:

{
  config = {
    plugins.copilot-lua = {
      enable = false;
      settings = {
        filetypes = {
          "*" = true;
        };
      };
    };
  };
}
