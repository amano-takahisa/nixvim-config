{ ... }:

let
  notebookDir = "~/ghq/personal/github.com/amano-takahisa/zk_notebooks";
in
{
  config.keymaps = [
    {
      mode = "n";
      key = "<leader>zn";
      action.__raw = ''
        function()
          if vim.fn.executable("zk") == 0 then
            vim.notify("zk is not installed", vim.log.levels.ERROR)
            return
          end

          vim.ui.input({ prompt = "Note title: " }, function(title)
            if not title or vim.trim(title) == "" then
              return
            end

            local notebook = vim.fn.expand("${notebookDir}")
            local result = vim.system({
              "zk", "new", notebook,
              "--notebook-dir=" .. notebook,
              "--print-path", "--no-input", "--title=" .. title,
            }, { text = true }):wait()

            if result.code ~= 0 then
              vim.notify("zk: " .. vim.trim(result.stderr), vim.log.levels.ERROR)
              return
            end

            vim.cmd.edit(vim.fn.fnameescape(vim.trim(result.stdout)))
          end)
        end
      '';
      options = {
        silent = true;
        desc = "New note";
      };
    }
    {
      mode = "n";
      key = "<leader>zf";
      action = ":Telescope find_files cwd=${notebookDir}<CR>";
      options = {
        silent = true;
        desc = "Find notes";
      };
    }
    {
      mode = "n";
      key = "<leader>zg";
      action = ":Telescope live_grep cwd=${notebookDir}<CR>";
      options = {
        silent = true;
        desc = "Search notes";
      };
    }
  ];
}
