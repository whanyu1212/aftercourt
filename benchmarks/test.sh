#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
awk -f fixture.awk | awk '
NR == 1 && $2 != "00001" {exit 1}
NR == 10000 && $2 != "10000" {exit 1}
NR > 10000 {
    if (NF != 3 || $1 < 0 || $1 > 9980 || $2 < 0 || $2 > 19 || $3 != (NR-10001)%60) exit 1
    if (NR <= 10240 && ($1 || $2)) exit 1
    if (NR == 10420 && $1 != 6265) exit 1
    if (NR == 10421 && $1 != 420 * 7919 % 9981) exit 1
}
END {if (NR != 10600) exit 1}'
trace() {
    awk 'BEGIN {
        print "AC ready 500"
        print "AC tick 0 0"
        for (i=0; i<900; i++) print "AC tick", 1000000 + i*10000, 60 + int(i*0.6)
        print "AC done 10000000"
        print "AC stats 100000 1.5 10485760"
    }'
}
result=$(trace | awk -v name=test -v round=1 -f metrics.awk)
[[ "$result" == "test,1,100.0,1.500,10.0,900,180,180,180,10.0,0,10.0" ]] || {
    echo "Unexpected summary $result" >&2
    exit 1
}
for filter in '/AC done/d' '/AC stats/d' 's/tick 0 0/tick 0 1/' 's/1000000 60/9000000 540/' 's/1\.5/nan/'; do
    if trace | sed "$filter" | awk -f metrics.awk 2>/dev/null; then
        echo "Accepted broken trace $filter" >&2
        exit 1
    fi
done
