{ ... }:

{
  config = {
    plugins.copilot-lua = {
      enable = true;
      settings = {
        filetypes = {
          "*" = true;
        };
      };
    };
  };
}
