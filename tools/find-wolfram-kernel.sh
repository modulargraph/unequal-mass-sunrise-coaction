#!/bin/sh

if [ -n "${WOLFRAM_KERNEL:-}" ] && [ -x "$WOLFRAM_KERNEL" ]; then
  printf '%s\n' "$WOLFRAM_KERNEL"
  exit 0
fi

best_candidate=""
best_count=1000000

for candidate in \
  "/Applications/Wolfram.app/Contents/MacOS/WolframKernel" \
  "/Applications/Mathematica.app/Contents/MacOS/WolframKernel" \
  "/Applications/Wolfram Engine.app/Contents/MacOS/WolframKernel"
do
  if [ -x "$candidate" ]; then
    count=$(ps ax -o command= | awk -v kernel="$candidate" \
      'index($0, kernel) { total += 1 } END { print total + 0 }')
    if [ "$count" -lt "$best_count" ]; then
      best_candidate="$candidate"
      best_count="$count"
    fi
  fi
done

if [ -n "$best_candidate" ]; then
  printf '%s\n' "$best_candidate"
  exit 0
fi

if command -v WolframKernel >/dev/null 2>&1; then
  command -v WolframKernel
  exit 0
fi

if command -v MathKernel >/dev/null 2>&1; then
  command -v MathKernel
  exit 0
fi

exit 1
