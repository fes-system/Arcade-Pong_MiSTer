# Pong behavior check

`behavior_tb.sv` checks the LS93 counter's edge, wrap and asynchronous reset,
and both score counters, including 11- and 15-point game-over thresholds.
`clocking_tb.sv` compares the vertical counter, paddle H3A, and ball-motion
state with their original event-clock circuits across frame resets and changing
inputs. `vblank_tb.sv` compares the two vblank-driven state elements with the
original 74LS107 model across blanking transitions and asynchronous resets.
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

Run the clock comparison through the same queue with a second owned `OUT`:

```sh
python3 "$FES/sources/misteross/scripts/verilator_jobs.py" run --stay --jobs 2 \
  --label pong-clock-behavior -- bash -c '
    set -e
    verilator --binary --timing -Wno-fatal --top-module clocking_tb -j 2 \
      --Mdir "$2" "$1/sim/clocking_tb.sv" "$1"/rtl/*.v
    "$2/Vclocking_tb"
  ' -- "$PWD" "$OUT"
```

The same command runs the vertical-blank comparison: replace `clocking_tb`
with `vblank_tb` in the top, source filename and executable.
