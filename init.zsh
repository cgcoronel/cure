#!/bin/zsh

CURE_VERSION="1.3.0"

cure_modules_dir="${CURE_HOME}/modules"
cure_functions_dir="${CURE_HOME}/functions"

if [[ ! -d "$cure_modules_dir" ]]; then
    echo "\nInstalling Cure in '$CURE_HOME'...\n"
    mkdir -p "$cure_modules_dir"
    source "${cure_functions_dir}/modules-init"
fi

# Ordered arrays, not an associative one: plugins load in the order of .modules.
cure_plugin_repos=()
cure_plugin_inits=()

while IFS=' ' read -r key value; do
    [[ -n "$key" && "$key" != \#* ]] || continue
    cure_plugin_repos+=("$key")
    cure_plugin_inits+=("$value")
done < "${CURE_HOME}/.modules"

# compinit must run after every completion plugin has extended fpath, and
# before syntax highlighting, which has to wrap the widgets compinit defines.
cure_compinit_done=0
cure_compinit() {
    (( cure_compinit_done )) && return
    cure_compinit_done=1

    local dump="${ZDOTDIR:-$HOME}/.zcompdump"
    local -a fresh_dump=( "$dump"(N.mh-24) )

    # The full check (new completions, insecure directories) costs most of
    # compinit's time: run it at most once a day and trust the dump otherwise.
    autoload -Uz compinit
    if (( ${#fresh_dump} )); then
        compinit -C -d "$dump"
    else
        compinit -d "$dump"
        # compinit leaves an unchanged dump untouched: renew its date, or every
        # shell after the first 24 hours would repeat the full check.
        touch "$dump"
    fi

    # A compiled dump loads faster; compile it in the background when it changes.
    if [[ -s "$dump" && ( ! -s "$dump.zwc" || "$dump" -nt "$dump.zwc" ) ]]; then
        zcompile "$dump" &!
    fi
}

fpath=(
     "$cure_modules_dir/zimfw/git-info/functions"
     ${fpath}
)

autoload -Uz -- coalesce git-action git-info

source "${cure_functions_dir}/modules-compile"
modules_to_compile=()

for (( i = 1; i <= ${#cure_plugin_repos}; i++ )); do
    repo="${cure_plugin_repos[i]}"
    init_file="${cure_plugin_inits[i]}"
    repo_dir="${cure_modules_dir}/${repo}"

    if [[ ! -d "$repo_dir" ]]; then
        echo "Installing module: '$repo'"
        # No credential prompt: GitHub asks for a login when a repository doesn't exist.
        if ! GIT_TERMINAL_PROMPT=0 git clone --quiet "https://github.com/${repo}" "${repo_dir}"; then
            echo "Cure: could not install '$repo'. It will be retried in the next shell." >&2
            continue
        fi
    fi

    if [[ -n "$init_file" && -f "${repo_dir}/${init_file}" ]]; then
        [[ "$repo" == *syntax-highlighting ]] && cure_compinit
        source "${repo_dir}/${init_file}"

        if [[ ! -s "${repo_dir}/${init_file}.zwc" || "${repo_dir}/${init_file}" -nt "${repo_dir}/${init_file}.zwc" ]]; then
            modules_to_compile+=("$repo_dir")
        fi
    fi
done

# New or updated modules are compiled in the background, ready for the next shell.
if (( ${#modules_to_compile} )); then
    ( for repo_dir in $modules_to_compile; do cure_compile_module "$repo_dir"; done ) &!
fi

cure_compinit

# Up and down search the history for what is already typed (both arrow encodings).
if (( ${+functions[history-substring-search-up]} )); then
    bindkey '^[[A' history-substring-search-up
    bindkey '^[OA' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
    bindkey '^[OB' history-substring-search-down
fi

source "${cure_functions_dir}/prompt-git"
source "${cure_functions_dir}/cure-help"

# Loop variables: this file is sourced, so they would stay in the user's shell.
unset i key value repo init_file repo_dir modules_to_compile

