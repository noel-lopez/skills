#!/usr/bin/env bash
# Usage: merge-chain.sh <integration-branch> <pr> [<pr>...]   (bottom to top)
set -u
B=$1
shift
PRS=("$@")
for i in "${!PRS[@]}"; do
  n=${PRS[$i]}
  IFS='|' read -r base mss rev st nc nf < <(gh pr view "$n" --json baseRefName,mergeStateStatus,reviewDecision,state,commits,changedFiles --jq '"\(.baseRefName)|\(.mergeStateStatus)|\(.reviewDecision // "")|\(.state)|\(.commits|length)|\(.changedFiles)"')
  echo "#$n base=$base state=$mss review=$rev commits=$nc files=$nf"
  if [ "$base" != "$B" ] || [ "$st" != OPEN ] || { [ -n "$rev" ] && [ "$rev" != APPROVED ]; } || [[ "$mss" == DIRTY || "$mss" == BLOCKED || "$mss" == BEHIND ]]; then
    echo "STOP at #$n"; exit 1
  fi
  gh pr merge "$n" --merge || { echo "STOP: merge failed at #$n"; exit 1; }
  echo "  merged: $(gh pr view "$n" --json state --jq .state)"
  next=${PRS[$((i+1))]:-}
  if [ -n "$next" ]; then
    # delete_branch_on_merge retargets the next PR asynchronously
    ok=
    for _ in $(seq 1 30); do
      nb=$(gh pr view "$next" --json baseRefName --jq .baseRefName)
      [ "$nb" = "$B" ] && { ok=1; break; }
      sleep 2
    done
    [ -z "$ok" ] && { echo "STOP: #$next did not change base (still on $nb)"; exit 1; }
  fi
done
echo DONE
