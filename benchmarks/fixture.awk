# Every adapter consumes the same labels and scripted UI states.
BEGIN {
    for (i = 1; i <= 10000; i++)
        printf "Shot %05d     %-11s     %-6s     %d ms\n", i, (i % 2 ? "Right wing" : "Left corner"), (i % 3 ? "Made" : "Missed"), 480 + i * 17 % 300
    for (i = 0; i < 600; i++) {
        first = i < 240 ? 0 : (i < 420 ? (i - 240) * 35 : i * 7919 % 9981)
        selected = i < 240 ? 0 : i % 20
        printf "%d %d %d\n", first, selected, i % 60
    }
}
