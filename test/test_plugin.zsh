#!/usr/bin/env zsh
setopt localoptions NO_shwordsplit
source "${0:A:h}/lib.zsh"

plugin="$PLUGIN_ROOT/zsh-jj.plugin.zsh"

test_case "sourcing the plugin twice registers the precmd hook once"
assert_eq "$(zsh -fc 'source "$1"; source "$1"; print ${#${(M)precmd_functions:#precmd_vcs_info}}' _ "$plugin")" "1"

test_case "plugin functions take precedence over other fpath entries"
assert_eq "$(zsh -fc 'source "$1"; print -r -- $fpath[1]' _ "$plugin")" "$PLUGIN_ROOT/functions"

test_case "prompt has a space after the lightning bolt"
assert_eq "$(cd / && zsh -fc 'source "$1"; print -rP -- "$PROMPT"' _ "$plugin" | sed 's/\x1b\[[0-9;]*m//g')" "⚡ ➜ / "

# Renders the VCS part of the bundled prompt in $1, without colors.
plugin_vcs_prompt() {
  (cd "$1" && zsh -fc 'source "$1"; vcs_info; print -rP -- "$vcs_info_msg_0_"' _ "$plugin") \
    | sed 's/\x1b\[[0-9;]*m//g'
}

repo=$(new_repo) || exit 1
(
  cd "$repo" || exit 1
  print base >! f.txt
  jj commit -m base >/dev/null 2>&1
  jj bookmark create '"a%F{red}b%n"' -r @- >/dev/null 2>&1
)
test_case "jj: percent signs in bookmark names are literal, also when sourced twice"
assert_eq "$(cd "$repo" && zsh -fc 'source "$1"; source "$1"; vcs_info; print -rP -- "$vcs_info_msg_0_"' _ "$plugin" | sed 's/\x1b\[[0-9;]*m//g')" ' (jj  "a%F{red}b%n")'

repo=$(new_repo) || exit 1
(
  cd "$repo" || exit 1
  print base >! f.txt
  jj commit -m base >/dev/null 2>&1
  jj bookmark create main -r @- >/dev/null 2>&1
  print ours >! f.txt
  jj commit -m ours >/dev/null 2>&1
  ours=$(jj log --no-graph -r @- -T commit_id)
  jj new main >/dev/null 2>&1
  print theirs >! f.txt
  jj commit -m theirs >/dev/null 2>&1
  jj new "$ours" @- >/dev/null 2>&1
)
test_case "jj: conflicts keep the prompt's format"
assert_eq "$(plugin_vcs_prompt "$repo")" " (jj ↑2 main|⚡)"

summary_and_exit
