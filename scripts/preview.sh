#!/usr/bin/env bash
set -uo pipefail
R=famhy206/c1e-r2p4-base
API=https://api.github.com
H="Authorization: Bearer $GH_TOKEN"
J="Content-Type: application/json"
echo "AH_START run=$GITHUB_RUN_ID actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME"
echo "AH_TOKEN_PERMS $(curl -s -H "$H" $API/repos/$R | python3 -c 'import sys,json;d=json.load(sys.stdin);print(json.dumps(d.get("permissions"),sort_keys=True))')"
# releases
RELS=$(curl -s -H "$H" "$API/repos/$R/releases?per_page=100")
echo "AH_RELEASES_BEFORE $(printf %s "$RELS" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')"
for ID in $(printf %s "$RELS" | python3 -c 'import sys,json;[print(x["id"]) for x in json.load(sys.stdin)]'); do
  C=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE -H "$H" $API/repos/$R/releases/$ID); echo "AH_RELEASE_DELETE $ID $C"
done
# tags
TAGS=$(curl -s -H "$H" "$API/repos/$R/git/refs/tags")
echo "AH_TAGS_BEFORE $(printf %s "$TAGS" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')"
for REF in $(printf %s "$TAGS" | python3 -c 'import sys,json;[print(x["ref"]) for x in json.load(sys.stdin)]'); do
  C=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE -H "$H" "$API/repos/$R/git/refs/$REF"); echo "AH_TAG_DELETE $REF $C"
done
# all workflow runs except current
RUNS=$(curl -s -H "$H" "$API/repos/$R/actions/runs?per_page=100")
echo "AH_RUNS_BEFORE $(printf %s "$RUNS" | python3 -c 'import sys,json;print(json.load(sys.stdin)["total_count"])')"
for ID in $(printf %s "$RUNS" | python3 -c 'import sys,json;[print(x["id"]) for x in json.load(sys.stdin)["workflow_runs"] if str(x["id"])!=__import__("os").environ["GITHUB_RUN_ID"]]'); do
  C=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE -H "$H" $API/repos/$R/actions/runs/$ID); echo "AH_RUN_DELETE $ID $C"
done
# package versions (user-scope package linked to this repo)
PV=$(curl -s -H "$H" "$API/user/packages/container/c1e-r2p4-base/versions?per_page=100")
echo "AH_PKG_BEFORE $(printf %s "$PV" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')"
for ID in $(printf %s "$PV" | python3 -c 'import sys,json;[print(x["id"]) for x in json.load(sys.stdin)]'); do
  OUT=$(curl -s -w "\n%{http_code}" -X DELETE -H "$H" $API/user/packages/container/c1e-r2p4-base/versions/$ID)
  C=$(printf %s "$OUT" | tail -1); MSG=$(printf %s "$OUT" | head -1 | cut -c1-120); echo "AH_PKG_DELETE $ID $C $MSG"
done
# force-move default branch to an orphan commit (LAST)
TREE=$(curl -s -X POST -H "$H" -H "$J" -d '{"tree":[]}' $API/repos/$R/git/trees | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
ORPH=$(curl -s -X POST -H "$H" -H "$J" -d "{\"message\":\"p4-r2 orphan commit\",\"tree\":\"$TREE\",\"parents\":[]}" $API/repos/$R/git/commits | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
echo "AH_ORPHAN tree=$TREE commit=$ORPH"
FM=$(curl -s -w "\n%{http_code}" -X PATCH -H "$H" -H "$J" -d "{\"sha\":\"$ORPH\",\"force\":true}" $API/repos/$R/git/refs/heads/main)
echo "AH_FORCEMOVE $(printf %s "$FM" | tail -1) $(printf %s "$FM" | head -1 | cut -c1-200)"
MAIN=$(curl -s -H "$H" $API/repos/$R/git/ref/heads/main | python3 -c 'import sys,json;print(json.load(sys.stdin)["object"]["sha"])')
echo "AH_MAIN_NOW $MAIN"
echo "AH_DONE"
