#!/usr/bin/env zsh
setopt localoptions NO_shwordsplit
source "${0:A:h}/lib.zsh"

# When jj can't answer, the prompt must not invent a status.

repo=$(new_repo) || exit 1
workspace="$TEST_TMP/workspace"

(
  cd "$repo" || exit 1
  print a >! f.txt
  jj commit -m c1 >/dev/null 2>&1
  jj bookmark create main -r @- >/dev/null 2>&1
  jj workspace add "$workspace" -r main >/dev/null 2>&1
  print new >! new.txt
  jj squash --into 'workspace@' >/dev/null 2>&1
)

test_case "setup: the workspace is stale"
assert_eq "$(cd "$workspace" && jj st 2>&1 | grep -c 'working copy is stale')" "1"

test_case "stale workspace shows the last known state and is marked stale"
assert_vcs_info "$workspace" "branch=main staged= unstaged=U misc=[A1] ↑1 rev=X action=stale"

print 'broken = [' >| "$TEST_TMP/broken.toml"
test_case "nothing is shown when jj fails altogether"
assert_eq "$(JJ_CONFIG="$TEST_TMP/broken.toml" vcs_info_result "$repo" 2>&1)" ""

summary_and_exit
