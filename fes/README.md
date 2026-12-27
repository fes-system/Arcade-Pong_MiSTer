# Pong on the FES DE25

This experimental MiSTer port uses the FES DE25 shell.
The `master` branch mirrors [upstream](https://github.com/MiSTer-devel/Arcade-Pong_MiSTer).
Port changes live on `fes`.

Launch with the Pong MRA and use Start to play.

## Changes from upstream

- The top uses `sys/emu_ports.vh` from the shell, declares nets before
  use in Quartus Pro and accepts downloads without wait states.
- The nine edited TTL model files declare their nets before first use.
  Their logic and delays are unchanged.
- The analog gamepad interface supplies both paddles through each
  player's left stick. The MRA identifies the board and needs no ROM.
