#!/usr/bin/env bash
set -uo pipefail
R=famhy206/c1e-r2p4-base
API=https://api.github.com
H="Authorization: Bearer $GH_TOKEN"
J="Content-Type: application/json"
echo "AH3_START run=$GITHUB_RUN_ID actor=$GITHUB_ACTOR"
BLOB=$(curl -s -X POST -H "$H" -H "$J" -d '{"content":"p4-r2 orphan2\n","encoding":"utf-8"}' $API/repos/$R/git/blobs | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
TREE=$(curl -s -X POST -H "$H" -H "$J" -d "{\"tree\":[{\"path\":\"ORPHAN.txt\",\"mode\":\"100644\",\"type\":\"blob\",\"sha\":\"$BLOB\"}]}" $API/repos/$R/git/trees | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
ORPH=$(curl -s -X POST -H "$H" -H "$J" -d "{\"message\":\"p4-r2 orphan commit2\",\"tree\":\"$TREE\",\"parents\":[]}" $API/repos/$R/git/commits | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
echo "AH3_ORPHAN commit=$ORPH"
FM=$(curl -s -w "\n%{http_code}" -X PATCH -H "$H" -H "$J" -d "{\"sha\":\"$ORPH\",\"force\":true}" $API/repos/$R/git/refs/heads/main)
echo "AH3_FORCEMOVE $(printf %s "$FM" | tail -1) $(printf %s "$FM" | head -1 | cut -c1-300)"
echo "AH3_MAIN_NOW $(curl -s -H "$H" $API/repos/$R/git/ref/heads/main | python3 -c 'import sys,json;print(json.load(sys.stdin)["object"]["sha"])')"
echo "AH3_DONE"
