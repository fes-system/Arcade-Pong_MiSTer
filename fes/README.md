# Pong on the FES DE25

This experimental MiSTer port uses the FES DE25 shell.
The `master` branch mirrors [upstream](https://github.com/MiSTer-devel/Arcade-Pong_MiSTer).
Port changes live on `fes`.

Launch with the Pong MRA and use Start to play.

## Changes from upstream

- The top uses `sys/emu_ports.vh` from the shell, declares nets before
  use in Quartus Pro and accepts downloads without wait states.
- The TTL model files declare nets before first use. The LS93 counters and
  player score counters use a single input clock instead of ripple clocks;
  the reset and score behavior is checked in `sim/behavior_tb.sv`.
- The vertical counter, paddle H3A and horizontal ball-motion state use
  master-clock enables in place of selected derived clocks. Their original
  event-clock behavior is checked in `sim/clocking_tb.sv`.
- Two vertical-blank-driven sound and ball state elements use the master
  clock with a blank-transition enable, checked in `sim/vblank_tb.sv`.
- The vertical ball counters use an hsync-edge enable on the master clock;
  `sim/dm9316_tb.sv` compares the counter with the original 9316 circuit.
- The analog gamepad interface supplies both paddles through each
  player's left stick. The MRA identifies the board and needs no ROM.
