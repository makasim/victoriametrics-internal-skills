#!/usr/bin/env bash
# Usage: git-base.sh
# Prints base branches of the current branch's remote (or origin), sorted by how many commits HEAD has
# since its merge-base with each. The first line is the base.

remote=$(git config "branch.$(git branch --show-current).remote" || echo origin)
base_branches="master|main|cluster|enterprise-[^/]+|lts-[^/]+"

all_branches=$(git for-each-ref --format='%(refname:short)' "refs/remotes/$remote")
candidates=$(echo "$all_branches" | grep -E "^$remote/($base_branches)$")

for b in $candidates; do
  # no common history with HEAD
  mb=$(git merge-base HEAD "$b") || continue
  n=$(git rev-list --count "$mb"..HEAD)
  # too far away to be the base
  [ "$n" -gt 1000 ] && continue
  echo "$n $b"
done | sort -n
