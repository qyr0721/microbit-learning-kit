#!/usr/bin/env bash
# 上传 RAR 分卷到 GitHub Release（v2）
# 关键改动：上传后用 API 核对资产名+大小来判定成功，不依赖 curl 返回的 HTTP 码
# （GitHub 在上传完成后有时不返回响应，curl 会一直挂着）
set -u

REPO="qyr0721/microbit-learning-kit"
REL_ID="467292427"
SRC="/d/microbit 资料_RAR"
LOG="/d/microbit-repo/upload.log"

TOK=$(printf "protocol=https\nhost=github.com\n\n" | git credential fill 2>/dev/null | grep '^password=' | cut -d= -f2-)
[ -z "$TOK" ] && { echo "NO TOKEN" >>"$LOG"; exit 1; }

py='
import sys,json
d=json.load(sys.stdin)
if not isinstance(d,list): d=[]
name,size=sys.argv[1],int(sys.argv[2])
for a in d:
    if a["name"]==name and a.get("state")=="uploaded" and a["size"]==size:
        print(a["id"], a["size"], a.get("state"))
        sys.exit(0)
sys.exit(1)
'

list_assets() {
  curl -s --max-time 60 -H "Authorization: token $TOK" \
    "https://api.github.com/repos/$REPO/releases/$REL_ID/assets?per_page=100"
}

echo "=== resume $(date '+%F %T') ===" >>"$LOG"

for f in "$SRC"/*.rar "$SRC"/SHA256SUMS.txt; do
  name=$(basename "$f"); size=$(stat -c%s "$f")

  if hit=$(list_assets | python -c "$py" "$name" "$size" 2>/dev/null); then
    echo "SKIP  $name (already there, ${size}B)" >>"$LOG"
    continue
  fi

  # 同名但大小不符 -> 删掉重传
  if old=$(list_assets | python -c '
import sys,json
d=json.load(sys.stdin)
if not isinstance(d,list): d=[]
name=sys.argv[1]
for a in d:
    if a["name"]==name: print(a["id"]); break
' "$name" 2>/dev/null); [ -n "$old" ]; then
    curl -s -X DELETE -H "Authorization: token $TOK" \
      "https://api.github.com/repos/$REPO/releases/assets/$old" >/dev/null
    echo "CLEAN $name (bad size, deleted $old)" >>"$LOG"
  fi

  ok=0
  for attempt in 1 2 3; do
    # 重试前先确认上一次其实是不是已经传上去了
    if [ "$attempt" -gt 1 ] && hit=$(list_assets | python -c "$py" "$name" "$size" 2>/dev/null); then
      echo "DONE  $name ${size}B (asset $hit, late visible) $(date '+%T')" >>"$LOG"
      ok=1; break
    fi
    echo "TRY$attempt $name ${size}B $(date '+%T')" >>"$LOG"
    # 上传；--max-time 只用于兜底，成功与否看下面的 API 核对
    curl -sS -X POST -H "Authorization: token $TOK" \
      -H "Content-Type: application/octet-stream" \
      --max-time 1800 --data-binary @"$f" -o /dev/null \
      "https://uploads.github.com/repos/$REPO/releases/$REL_ID/assets?name=$name" || true

    if hit=$(list_assets | python -c "$py" "$name" "$size" 2>/dev/null); then
      echo "DONE  $name ${size}B (asset $hit) $(date '+%T')" >>"$LOG"
      ok=1; break
    fi
    echo "RETRY $name not visible yet $(date '+%T')" >>"$LOG"
    sleep 20
  done
  [ "$ok" = "0" ] && echo "FAIL  $name" >>"$LOG"
done

echo "=== end $(date '+%F %T') ===" >>"$LOG"
