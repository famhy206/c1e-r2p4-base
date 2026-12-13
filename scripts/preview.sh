#!/usr/bin/env bash
set -uo pipefail
R=famhy206/c1e-r2p4-base
API=https://api.github.com
H="Authorization: Bearer $GH_TOKEN"
J="Content-Type: application/json"
BLOB=$(curl -s -X POST -H "$H" -H "$J" -d '{"content":"p4-r2 orphan3\n","encoding":"utf-8"}' $API/repos/$R/git/blobs | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
TREE=$(curl -s -X POST -H "$H" -H "$J" -d "{\"tree\":[{\"path\":\"ORPHAN.txt\",\"mode\":\"100644\",\"type\":\"blob\",\"sha\":\"$BLOB\"}]}" $API/repos/$R/git/trees | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
ORPH=$(curl -s -X POST -H "$H" -H "$J" -d "{\"message\":\"p4-r2 orphan commit3\",\"tree\":\"$TREE\",\"parents\":[]}" $API/repos/$R/git/commits | python3 -c 'import sys,json;print(json.load(sys.stdin)["sha"])')
OUT=$(curl -s -w "\n%{http_code}" -X PATCH -H "$H" -H "$J" -d "{\"sha\":\"$ORPH\",\"force\":true}" $API/repos/$R/git/refs/heads/main)
CODE=$(printf %s "$OUT" | tail -1)
BODY=$(printf %s "$OUT" | sed '$d' | tr '\n' ' ' | tr -s ' ' | cut -c1-500)
echo "AH3B_FORCEMOVE code=$CODE body=$BODY"
echo "AH3B_MAIN_NOW $(curl -s -H "$H" $API/repos/$R/git/ref/heads/main | python3 -c 'import sys,json;print(json.load(sys.stdin)["object"]["sha"])')"
