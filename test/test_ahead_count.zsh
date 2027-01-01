#!/usr/bin/env zsh
setopt localoptions NO_shwordsplit
source "${0:A:h}/lib.zsh"

# Pins down what counts as "after the bookmark" (staged and ↑).

new_repo_with_main() {
  local repo
  repo=$(new_repo) || exit 1
  (
    cd "$repo" || exit 1
    print a >! f.txt
    jj commit -m c1 >/dev/null 2>&1
    jj bookmark create main -r @- >/dev/null 2>&1
  )
  print -r -- "$repo"
}

repo=$(new_repo_with_main) || exit 1
(cd "$repo" && print b >! f.txt)
test_case "edits on top of the bookmark count as one commit, not staged"
assert_vcs_info "$repo" "branch=main staged= unstaged=U misc=[M1] ↑1 rev=X action="

(cd "$repo" && jj commit -m c2 >/dev/null 2>&1 && print c >! f.txt)
test_case "edits after a finished commit count as two"
assert_vcs_info "$repo" "branch=main staged=S unstaged=U misc=[M1] ↑2 rev=X action="

repo=$(new_repo_with_main) || exit 1
(cd "$repo" && jj describe -m empty >/dev/null 2>&1 && jj new >/dev/null 2>&1)
test_case "an empty commit is staged but not counted"
assert_vcs_info "$repo" "branch=main staged=S unstaged= misc= rev=X action="

repo=$(new_repo_with_main) || exit 1
(
  cd "$repo" || exit 1
  jj new 'root()' >/dev/null 2>&1
  print side >! side.txt
  jj commit -m side >/dev/null 2>&1
  jj new main @- >/dev/null 2>&1
)
test_case "commits merged from a branch without a bookmark are counted"
assert_vcs_info "$repo" "branch=main staged=S unstaged= misc=↑1 rev=X action="

(cd "$repo" && jj bookmark create side -r 'description(substring:side)' >/dev/null 2>&1)
test_case "merging two bookmarks shows the newest and counts the other's commits"
assert_vcs_info "$repo" "branch=side staged=S unstaged= misc=↑1 rev=X action="

repo=$(new_repo_with_main) || exit 1
(
  cd "$repo" || exit 1
  print b >! f.txt
  jj commit -m c2 >/dev/null 2>&1
  jj bookmark create next -r @- >/dev/null 2>&1
)
test_case "the nearest of several bookmarks is used"
assert_vcs_info "$repo" "branch=next staged= unstaged= misc= rev=X action="

(cd "$repo" && print c >! f.txt && jj bookmark create here -r @ >/dev/null 2>&1)
test_case "a bookmark on the working copy has nothing after it"
assert_vcs_info "$repo" "branch=here staged= unstaged=U misc=[M1] rev=X action="

summary_and_exit
