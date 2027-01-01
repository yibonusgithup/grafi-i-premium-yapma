#!/bin/bash
# Kotlin ile JS ayni modeli ve ayni kalite kararlarini uretiyor mu? kotlinc yolda olmali (ya da KOTLINC=...).
set -e; cd "$(dirname "$0")"; K=../.claude/skills/premium/kod; T=$(mktemp -d)
node model.mjs > "$T/js.txt"
"${KOTLINC:-kotlinc}" $K/Modelleme.kt $K/Kalite.kt Esitlik.kt -include-runtime -d "$T/e.jar" 2> >(grep -v JAVA_TOOL >&2)
java -jar "$T/e.jar" > "$T/kt.txt" 2>/dev/null
diff "$T/js.txt" "$T/kt.txt" && echo "ESIT: $(wc -l < "$T/js.txt") satir"
