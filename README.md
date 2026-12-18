# dotfiles

My [Omarchy](https://omarchy.org) desktop: Hyprland config, shell settings, terminals and 26 themes.

![One wallpaper from each theme](assets/themes.jpg)

The earlier [HyDE](https://github.com/HyDE-Project/HyDE) setup is on the [`hyde`](https://github.com/ExploitEngineer/dotfiles/tree/hyde) branch.

## Install

You need Omarchy. The clone is about 1 GB or more because the themes carry their wallpapers.

```sh
git clone --depth 1 https://github.com/ExploitEngineer/dotfiles.git
cd dotfiles
./install.sh -n   # list what would change
./install.sh
```

The script copies files into your home directory.
It saves each file it replaces under `~/.dotfiles-backup/`.

Eight themes come from other authors, listed in [`themes.txt`](themes.txt).
Install them from their own repositories:

```sh
while read -r url; do omarchy theme install "$url"; done < themes.txt
```

## Packages

| Package | Contents |
|---|---|
| `hypr` | Hyprland, input, monitor and key bindings |
| `omarchy` | Shell settings, theme hooks, and a bar and a system monitor plugin that are turned off |
| `themes` | 18 themes converted from HyDE, and my extra wallpapers |
| `terminal` | Alacritty, foot, Ghostty, kitty |
| `cli` | cava |
| `shell` | `.bashrc` |
| `bin` | `omarchy-opacity`, which changes window opacity |
| `services` | Playwright MCP user service |

`monitors.lua` and the NVIDIA block in `hyprland.lua` match my laptop. Check them before you use them.

`services` is not installed by default.
It starts a browser automation server on `127.0.0.1:8931` with no password:

```sh
./install.sh services
systemctl --user enable --now playwright-mcp.service
```

## Update the repository

`./update.sh` copies the tracked files from your home directory back into the repository.
Copy a new file in by hand once.

## License

[MIT](LICENSE) for the configuration and scripts.
The wallpapers and third-party themes belong to their authors.
