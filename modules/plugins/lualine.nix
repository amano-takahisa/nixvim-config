let
  activeSelectionHighlight = {
    __raw = ''
      (function()
        if vim.fn.hostname():match("^[^.]+") == "tw" then
          return "lualine_a_normal"
        end
        return nil
      end)()
    '';
  };
in
{ ... }:

{
  config = {
    plugins.lualine = {
      enable = true;
      settings = {
        options = {
          always_divide_middle = false;
          theme = {
            __raw = ''
              (function()
                if vim.fn.hostname():match("^[^.]+") ~= "tw" then
                  return "auto"
                end

                local theme = vim.deepcopy(require("lualine.themes.tokyonight-night"))
                local green = "#9ece6a"
                local bar = "#202e19"
                local original_normal = theme.normal.a.bg

                -- Keep Tokyo Night's mode distinction, swapping blue and green
                -- so normal mode is green while insert mode remains distinct.
                theme.normal.a.bg = green
                theme.normal.b.fg = green
                theme.insert.a.bg = original_normal
                theme.insert.b.fg = original_normal

                theme.normal.c.bg = bar
                theme.inactive.a.bg = bar
                theme.inactive.b.bg = bar
                theme.inactive.c.bg = bar
                return theme
              end)()
            '';
          };
        };
        sections = {
          lualine_a = [ "mode" ];
          lualine_b = [ "branch" "diff" "diagnostics" ];
          lualine_c = [ "filename" ];
          lualine_x = [ "encoding" "fileformat" "filetype" ];
          lualine_y = [ "progress" ];
          lualine_z = [ "location" ];
        };
        inactive_sections = {
          lualine_a = [ ];
          lualine_b = [ ];
          lualine_c = [ "filename" ];
          lualine_x = [ "location" ];
          lualine_y = [ ];
          lualine_z = [ ];
        };
        tabline = {
          # show buffers and file path
          lualine_a = [{
            __unkeyed-1 = "buffers";
            show_filename_only = false;
            path = 3;
            buffers_color.active = activeSelectionHighlight;
          }];
          lualine_b = [ ];
          lualine_c = [ ];
          lualine_x = [ ];
          lualine_y = [ ];
          lualine_z = [{ __unkeyed-1 = "tabs"; tabs_color.active = activeSelectionHighlight; }];
        };
      };
    };
  };
}
