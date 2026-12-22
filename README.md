# Cure

![version](https://img.shields.io/badge/version-v1.3.0-df5e88)

<img align="right" height="80" alt="Cure logo" src="images/logo.png">

**Cure** is a small plugin manager for Zsh. It installs plugins from GitHub, loads them in the order you choose, and comes with a prompt, completions, autosuggestions, and syntax highlighting already set up.

## Requirements

- Zsh
- Git

## Installation

Add this to your `.zshrc` and open a new terminal:

```zsh
CURE_HOME=${ZDOTDIR:-${HOME}}/.cure

if [ ! -d "$CURE_HOME" ]; then
  git clone https://github.com/cgcoronel/cure "$CURE_HOME"
fi

source ${CURE_HOME}/init.zsh
```

The first shell downloads Cure and its default plugins, so it takes longer to open.

If another tool adds completions through `fpath`, such as Homebrew, set that up **before** this block. Cure runs `compinit` for you, so you don't need to call it in your `.zshrc`.

## Commands

| Command          | What it does                                                |
|------------------|-------------------------------------------------------------|
| `cure update`    | Updates every plugin and restarts the shell                 |
| `cure upgrade`   | Updates Cure itself and restarts the shell                  |
| `cure version`   | Shows the installed version                                 |
| `cure uninstall` | Deletes Cure and its plugins, after asking for confirmation |

Restarting replaces the current shell, so variables and functions you defined by hand in that session are lost. If the shell has suspended or background jobs, Cure updates but doesn't restart it: open a new terminal to load the changes.

If an update fails, Cure says what failed; when nothing could be updated, the shell isn't restarted.

## Plugins

### Included by default

| Plugin | What it adds |
|--------|--------------|
| [zimfw/environment](https://github.com/zimfw/environment) | Zsh options |
| [zimfw/asciiship](https://github.com/zimfw/asciiship) | Prompt |
| [zimfw/git-info](https://github.com/zimfw/git-info) | Git information for the prompt |
| [zimfw/input](https://github.com/zimfw/input) | Key bindings |
| [zsh-users/zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Suggestions as you type |
| [zsh-users/zsh-completions](https://github.com/zsh-users/zsh-completions) | More completions |
| [zdharma-continuum/fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting) | Syntax highlighting |
| [zsh-users/zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search) | Up and down search the history for what you already typed |

### Add a plugin

Plugins are listed in `$CURE_HOME/.modules`, one per line: the GitHub repository, a space, and the file to load.

```zsh
# <owner>/<repository> <file to load>
zsh-users/zsh-autosuggestions zsh-autosuggestions.zsh
```

Open a new terminal to install and load it. Lines that start with `#` are ignored.

Plugins load from top to bottom. Put the ones that add completions **above** the syntax highlighting plugin, because Cure runs `compinit` just before loading it.

### Remove a plugin

Delete its line from `.modules` and open a new terminal. To free the disk space too, delete its folder, `$CURE_HOME/modules/<owner>/<repository>`.

## Troubleshooting

**`Cure: could not install '<plugin>'`**: check your connection and the repository name in `.modules`. Cure tries again each time you open a shell.

**A new completion doesn't show up**: Cure does the full completion check at most once a day. To force it, delete the cache and open a new terminal:

```zsh
rm -f "${ZDOTDIR:-$HOME}"/.zcompdump{,.zwc}
```

## Uninstalling

1. Run `cure uninstall`.
2. Remove the [installation block](#installation) from your `.zshrc`.

## Screenshots

### Prompt

<img alt="Prompt" src="images/prompt.jpeg">

### Autocompletion

<img alt="Autocompletion" src="images/autocomplete.jpeg">

### Syntax highlighting

<img alt="Syntax highlighting" src="images/syntax-highlighting.jpeg">
