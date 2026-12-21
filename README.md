# nixvim-config

takahisa's personal [Nixvim](https://github.com/nix-community/nixvim) configuration,
extracted from [`nixos-config`](https://github.com/amano-takahisa/nixos-config) so it
can be used either as a throwaway editor on any machine with Nix, or installed
declaratively via home-manager.

## Use it temporarily on any Nix machine

No installation, no home-manager — just run it:

```sh
nix run github:amano-takahisa/nixvim-config
# add --extra-experimental-features "nix-command flakes" if necessary.
```

This launches a self-contained Neovim with the full configuration. Editor
infrastructure (ripgrep, fd, fzf, git, lazygit, plantuml) is bundled so
telescope, lazygit, etc. work out of the box. Language toolchains (rustc, node,
python, ...) are intentionally **not** bundled and are expected from the host
project.

## Install it via home-manager

Add this flake as an input and import its home-manager module:

```nix
{
  inputs.nvim-config.url = "github:amano-takahisa/nixvim-config";
  inputs.nvim-config.inputs.nixpkgs.follows = "nixpkgs";

  # in your home-manager modules list:
  #   nvim-config.homeModules.default
}
```

The module bundles Nixvim's own home-manager module, enables it, and sets it as
the default editor. The package set follows your `nixpkgs` (via the `follows`
above), while Nixvim's plugin set stays on Nixvim's pinned nixpkgs (per upstream
guidance).

## Layout

```
flake.nix          # outputs: packages.default (nix run), homeModules.default
modules/           # the Nixvim configuration (nixvim-level modules)
  default.nix      #   aggregator: imports config/colorschemes/plugins,
                   #   injects plantuml-lsp, declares bundled extraPackages
  config/          #   options, keymaps
  colorschemes/    #   tokyonight
  plugins/         #   one file per plugin
pkgs/plantuml-lsp/ # locally-built PlantUML language server
```

The same `modules/` tree feeds both outputs: `makeNixvimWithModule` for the
standalone package, and `programs.nixvim.imports` for the home-manager module.

## Development

```sh
nix run .              # run the local checkout
nix build .#packages.x86_64-linux.default
```

When iterating from `nixos-config` before changes are pushed here:

```sh
nixos-rebuild ... --override-input nvim-config path:/path/to/nixvim-config
```

## Local AI code completion on `tw`

Minuet provides Copilot-style inline suggestions using the existing CUDA-enabled
Ollama service on `tw` (`127.0.0.1:11435`). It uses Qwen2.5-Coder 14B Base for
fill-in-the-middle completion. Download the model once on `tw`:

```sh
OLLAMA_HOST=127.0.0.1:11435 ollama pull qwen2.5-coder:14b-base
```

Automatic suggestions are requested after a 1.2-second typing pause in insert
mode, with up to 8192 characters of surrounding code. The following insert-mode
mappings control them:

| Key | Action |
| --- | --- |
| `Tab` | Accept the entire suggestion |
| `Right` | Accept one line |
| `Alt-]` | Request a suggestion manually |
| `Ctrl-]` or `Esc` | Dismiss the suggestion |

Without a visible suggestion, these keys perform their usual insert-mode
actions. Press `Esc` again after dismissing a suggestion to leave insert mode.

Use `:Minuet virtualtext toggle` to toggle automatic suggestions in the current
buffer. The existing nvim-cmp menu still works with its usual mappings.
To check GPU utilization after requesting a completion, run
`OLLAMA_HOST=127.0.0.1:11435 ollama ps`.

## Automated input updates

`.github/workflows/update-flake-inputs.yml` runs on the 1st and 15th at 03:00 UTC
(12:00 JST). It runs `nix flake update`, builds
`packages.x86_64-linux.default`, and pushes the updated `flake.lock` to `main`
only when the build succeeds. If the update breaks the build, nothing is pushed
and the failed run shows up in Actions.

Trigger it manually with `gh workflow run update-flake-inputs`.

`nixos-config` keeps its own lock, so it must run
`nix flake update nvim-config` (then `./rebuild.sh <host> switch`) to pick up the
new revision.

