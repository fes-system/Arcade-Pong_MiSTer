/*
  MIT License

  Copyright (c) 2019 Richard Eng

  Permission is hereby granted, free of charge, to any person obtaining a copy
  of this software and associated documentation files (the "Software"), to deal
  in the Software without restriction, including without limitation the rights
  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  copies of the Software, and to permit persons to whom the Software is
  furnished to do so, subject to the following conditions:

  The above copyright notice and this permission notice shall be included in all
  copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  SOFTWARE.
*/

/*
  Pong - Horizontal Sync Circuit
  ------------------------------
*/
`default_nettype none

module hsync
(
    input wire  mclk, _hreset, h16, h32, h64, h32_toggle,
    output wire hblank, _hblank, _hsync, hsync_rise, hsync_fall
);

// hack-hack: "and" with clock to simulate propagation delay of ripple counter...
srlatch h5bc(~mclk, ~(h16 & h64), _hreset, _hblank, hblank);
assign _hsync = ~(hblank & h32);
// Predict the hsync transition at the falling master edge so consumers use
// the same edge as the original event clock, with a timed clock enable.
wire next_h32 = _hreset && (h32 ^ h32_toggle);
wire next_hblank = !_hreset || (!(h16 && h64) && hblank);
wire next_hsync_n = ~(next_hblank && next_h32);
assign hsync_rise = !_hsync && next_hsync_n;
assign hsync_fall = _hsync && !next_hsync_n;

endmodule

