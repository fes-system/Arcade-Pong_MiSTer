# Pong behavior check

`behavior_tb.sv` checks the LS93 counter's edge, wrap and asynchronous reset,
and both score counters, including 11- and 15-point game-over thresholds.
Run it with Verilator through the FES queue, with `FES` naming a FES checkout
and `OUT` an owned scratch directory:

```sh
python3 "$FES/sources/misteross/scripts/verilator_jobs.py" run --stay --jobs 2 \
  --label pong-behavior -- bash -c '
    set -e
    verilator --binary --timing -Wno-fatal --top-module behavior_tb -j 2 \
      --Mdir "$2" "$1/sim/behavior_tb.sv" "$1/rtl/ls93.v" \
      "$1/rtl/score_counters.v" "$1/rtl/ls00.v" "$1/rtl/ls20.v" \
      "$1/rtl/ls04.v" "$1/rtl/ls02.v" "$1/rtl/ls10.v"
    "$2/Vbehavior_tb"
  ' -- "$PWD" "$OUT"
```
