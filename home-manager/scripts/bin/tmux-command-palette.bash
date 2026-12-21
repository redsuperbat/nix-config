#!/usr/bin/env bash
# Fuzzy tmux command palette, meant to run inside `tmux display-popup -E`.
#   Enter  run the highlighted command (or the typed text verbatim if it contains a space)
#   Tab    complete the highlighted command name into the input, to add arguments
#   C-n/j, C-p/k  move down/up
#   M-p/n  previous/next entry from history
set -uo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/tmux-command-palette"
mkdir -p "$state_dir"
history_file="$state_dir/history"

dim=$'\e[2m'
reset=$'\e[0m'

# "name (alias) usage" -> "name<TAB>(alias)<TAB>usage", padded and with the usage dimmed; fzf matches only on name/alias
entries=$(tmux list-commands | awk -v dim="$dim" -v reset="$reset" '{
	name = $1; alias = ""; rest = ""
	if ($2 ~ /^\(/) { alias = $2; start = 3 } else { start = 2 }
	for (i = start; i <= NF; i++) rest = rest (rest == "" ? "" : " ") $i
	printf "%-20s\t%-10s\t%s%s%s\n", name, alias, dim, rest, reset
}')

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

query=""
error=""
while true; do
	out=$(fzf <<<"$entries" \
		--ansi \
		--reverse \
		--no-scrollbar \
		--info=inline-right \
		--prompt=': ' \
		--pointer='▌' \
		--gutter=' ' \
		--delimiter='\t' \
		--nth=1,2 \
		--tabstop=1 \
		--print-query \
		--query="$query" \
		--header="$error" \
		--history="$history_file" \
		--bind='tab:transform-query(printf "%s " $(echo {1}))' \
		--bind='ctrl-n:down,ctrl-j:down,ctrl-p:up,ctrl-k:up,alt-p:prev-history,alt-n:next-history' \
		--color='bg:#1f1f28,bg+:#363a4f,hl:#f5a97f,hl+:#f5a97f,pointer:#f5a97f,prompt:#8bd5ca,info:#6e738d,header:#ed8796')
	[[ $? -eq 130 ]] && exit 0 # Esc / C-c

	query=$(sed -n 1p <<<"$out")
	selected=$(sed -n 2p <<<"$out" | cut -f1 | tr -d ' ')

	# Typed arguments, or nothing matched: run what was typed. Otherwise run the highlighted command.
	if [[ "$query" == *" "* || -z "$selected" ]]; then
		cmd="$query"
	else
		cmd="$selected"
	fi
	cmd="${cmd#"${cmd%%[![:space:]]*}"}" # trim leading whitespace
	[[ -z "$cmd" ]] && exit 0

	# Run through source-file so tmux parses it exactly like the built-in command prompt would
	printf '%s\n' "$cmd" >"$tmp"
	if output=$(tmux source-file "$tmp" 2>&1); then
		# Commands with output (list-keys, show-options, ...) are shown in a pager before the popup closes
		if [[ -n "$output" ]]; then less -R +g <<<"$output"; fi
		exit 0
	fi

	# Failed (e.g. missing arguments): reopen with the command in the input and the error as header
	error="${output#"$tmp":1: }"
	query="${cmd% } "
done
