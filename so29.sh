#!/bin/bash
for D in 2027-01-01 2026-12-31 2026-12-01 2026-06-01 2026-01-15 2025-12-01 2025-06-01 2024-12-01 2024-06-01 2023-12-01 2023-06-01 2023-02-01; do
  awk -v d="$D" -F'\t' '$2 ~ d {c++; s+=$1} END{printf "%s cnt=%d total=%.0fMB\n", d, c, s/1048576}' /tmp/objn.tsv
done
echo "== 2027-01-01 breakdown =="
grep '2027-01/2027-01-01/' /tmp/objn.tsv | awk -F'\t' '{n=$2; sub(/^[0-9-]+\/[0-9-]+\/archive-/,"",n); printf "%7.1fMB %s\n", $1/1048576, n}' | sort -rn
