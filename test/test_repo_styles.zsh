#!/usr/bin/env zsh
setopt localoptions NO_shwordsplit
source "${0:A:h}/lib.zsh"

# The last part of a vcs_info style context is the repository's directory name.

repo=$(new_repo) || exit 1

(
  cd "$repo" || exit 1
  print a >! f.txt
  jj commit -m c1 >/dev/null 2>&1
  jj bookmark create main -r @- >/dev/null 2>&1
  print b >! f.txt
)

zstyle ":vcs_info:jj:*:${repo:t}" check-for-changes false
test_case "check-for-changes can be turned off for one repository"
assert_vcs_info "$repo" "branch=main staged= unstaged= misc= rev=X action="

zstyle ":vcs_info:jj:*:${repo:t}" formats "custom %b"
test_case "formats can be set for one repository"
assert_vcs_info "$repo" "custom main"

summary_and_exit
