{ config, lib, pkgs, ... }:

{
  config = {
    extraPackages = [ pkgs.curl ];

    plugins.minuet = {
      enable = true;
      # The shared configuration is also used by hosts without an Ollama server.
      callSetup = false;
      luaConfig.content = ''
        if vim.fn.hostname():match("^[^.]+") == "tw" then
          require('minuet').setup(${lib.nixvim.toLuaObject config.plugins.minuet.settings})

          local action = require('minuet.virtualtext').action

          local function map_suggestion(key, method, desc)
            local fallback = vim.fn.maparg(key, 'i', false, true)
            vim.keymap.set('i', key, function()
              if action.is_visible() then
                return "<Cmd>lua require('minuet.virtualtext').action." .. method .. "()<CR>"
              end
              -- Preserve Neovim's native snippet navigation on Tab.
              if fallback.expr == 1 and fallback.callback then
                return fallback.callback()
              end
              return key
            end, { expr = true, silent = true, desc = desc })
          end

          map_suggestion('<Tab>', 'accept', 'Accept AI suggestion')
          map_suggestion('<Right>', 'accept_line', 'Accept one line of AI suggestion')
          map_suggestion('<C-]>', 'dismiss', 'Dismiss AI suggestion')
          map_suggestion('<Esc>', 'dismiss', 'Dismiss AI suggestion or leave insert mode')
        end
      '';

      settings = {
        provider = "openai_fim_compatible";
        n_completions = 1;
        context_window = 8192;
        debounce = 1200;
        throttle = 800;
        request_timeout = 15;
        enable_predicates = [
          { __raw = "function() return vim.bo.buftype == '' and vim.bo.modifiable end"; }
        ];

        provider_options.openai_fim_compatible = {
          name = "Ollama";
          end_point = "http://127.0.0.1:11435/v1/completions";
          # model = "qwen2.5-coder:7b-base";
          model = "qwen2.5-coder:14b-base";
          # Ollama's local API does not require authentication.
          api_key.__raw = "function() return 'ollama' end";
          stream = true;
          optional = {
            max_tokens = 64;
            temperature = 0.1;
            top_p = 0.9;
          };
        };

        virtualtext = {
          auto_trigger_ft = [ "*" ];
          show_on_completion_menu = false;
          keymap = {
            next = "<M-]>";
          };
        };
      };
    };
  };
}
