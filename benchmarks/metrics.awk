# Callback spacing is not display presentation time. Keep repeated states in
# the gap distribution, but count each 60 Hz script position only once.
function gap(us) {
    if (us > 25000) long_gaps++
    if (us > worst) worst = us
    histogram[int((us + 50) / 100)]++
    gaps++
}
$1 == "AC" && $2 == "ready" {
    if (NF != 3 || $3 !~ /^[0-9]+$/ || ticks) bad = 1
    ready++
    next
}
$1 == "AC" && $2 == "tick" {
    if (NF != 4 || $3 !~ /^[0-9]+$/ || $4 !~ /^[0-9]+$/ ||
        $3 < previous || $4 != int($3 * 60 / 1000000) ||
        $4 >= 600 || (!ticks && $3 != 0) || done) bad = 1
    if ($3 >= 1000000) {
        if (previous >= 1000000) gap($3 - previous)
        if (!seen[$4]++) count[int(($4 - 60) / 180)]++
        callbacks++
    }
    previous = $3
    ticks++
    next
}
$1 == "AC" && $2 == "done" {
    if (NF != 3 || $3 !~ /^[0-9]+$/ || $3 < 10000000 || $3 > 20000000) bad = 1
    else if (previous >= 1000000) gap($3 - previous)
    done++
    next
}
$1 == "AC" && $2 == "stats" {
    if (!done || NF != 5 || $3 !~ /^[0-9]+$/ ||
        $4 !~ /^[0-9]+([.][0-9]+)?$/ || $5 !~ /^[0-9]+$/) bad = 1
    stats++
    window = $3
    cpu = $4
    rss = $5
}
END {
    if (bad || ready != 1 || done != 1 || stats != 1 || !gaps ||
        window <= 0 || cpu <= 0 || rss <= 0) {
        print "Invalid or incomplete run: " FILENAME > "/dev/stderr"
        exit 1
    }
    for (bucket = 0; bucket <= int(worst / 100) + 1; bucket++) {
        total += histogram[bucket]
        if (total >= gaps * 0.95) break
    }
    printf "%s,%d,%.1f,%.3f,%.1f,%d,%d,%d,%d,%.1f,%d,%.1f\n", name, round, window / 1000, cpu, rss / 1048576, callbacks, count[0], count[1], count[2], bucket / 10, long_gaps, worst / 1000
}
