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

The same command runs the 9316 counter comparison: replace `clocking_tb`
with `dm9316_tb` in the top, source filename and executable.

`paired_tb.sv` compares the whole board with fork commit `baae85bed895963ab85d27e0cc74472876384281`,
including adaptive paddles and collision counts. `hsync_tb.sv` checks the
predicted sync edges and paddle control changes just after the sampling edge.
`vball_tb.sv` checks the predicted high-counter carry and sound collision priority.
`speed_tb.sv` compares the speed counter and motion through held hit pulses,
asynchronous resets, saturation and frame boundaries. The full-board paired
bench also checks the paddle and sync geometry that bounds hit-sound pulses. With that commit extracted into
an owned `REF` folder, and owned empty `REFNS` and `OUT` folders:

```sh
python3 sim/namespace_reference.py --reference "$REF" --output "$REFNS"
python3 "$FES/sources/misteross/scripts/verilator_jobs.py" run --stay --jobs 2 \
  --label pong-paired -- bash -c '
    set -e
    verilator --binary --timing -Wno-fatal --top-module paired_tb -j 2 \
      --Mdir "$3" "$1/sim/paired_tb.sv" "$1"/rtl/*.v "$2"/*.v
    "$3/Vpaired_tb"
  ' -- "$PWD" "$REFNS" "$OUT"
```

To run the sync and paddle boundary check, use the same paired command with
`hsync_tb` in the top, source filename and executable.

The sync command also runs the ball carry check: use `vball_tb` in the top,
source filename and executable.

The sync command also runs the speed check: use `speed_tb` in the top, source
filename and executable. Its hit pulses model the board guarantee described
in `rtl/ball_horizontal_move.v`, rather than arbitrary sub-cycle pulses.
