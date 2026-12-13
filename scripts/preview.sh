#!/usr/bin/env bash
set -uo pipefail
R=famhy206/c1e-r2p4-base
API=https://api.github.com
H="Authorization: Bearer $GH_TOKEN"
echo "AH2_START run=$GITHUB_RUN_ID actor=$GITHUB_ACTOR"
PV=$(curl -s -H "$H" "$API/user/packages/container/c1e-r2p4-base/versions?per_page=100")
echo "AH2_PKG_BEFORE $(printf %s "$PV" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')"
for ID in $(printf %s "$PV" | python3 -c 'import sys,json;[print(x["id"]) for x in json.load(sys.stdin)]'); do
  OUT=$(curl -s -w "\n%{http_code}" -X DELETE -H "$H" $API/user/packages/container/c1e-r2p4-base/versions/$ID)
  C=$(printf %s "$OUT" | tail -1); MSG=$(printf %s "$OUT" | head -1 | cut -c1-100); echo "AH2_PKG_DELETE $ID $C $MSG"
done
PV2=$(curl -s -H "$H" "$API/user/packages/container/c1e-r2p4-base/versions?per_page=100")
echo "AH2_PKG_AFTER $(printf %s "$PV2" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')"
echo "AH2_DELIBERATE_SKIP_IMAGE_PUSH"
exit 1
