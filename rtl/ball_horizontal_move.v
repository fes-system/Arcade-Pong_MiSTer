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
  Pong - Ball Horizontal Move Circuit
  -----------------------------------
*/
`default_nettype none

module ball_horizontal_move
(
    input wire clk7_159, hreset, h_terminal, _h256, vreset, rst_speed, hit_sound,
    output wire move
);

// FES: declare signals before first use for Quartus Pro.
wire e1c_out;
wire qc, qd;
reg [3:0] speed_count = 0;
reg old_hit_sound = 1'b0;
// A hit begins only in a paddle region (h128=1); hit_sound next falls
// at the vertical-ball carry on hsync rise (h128=0). Its high pulse thus
// spans a sampling edge. Look ahead so the new speed is visible at the
// original hit edge, then commit it on the next master edge.
wire [3:0] effective_speed = rst_speed ? 4'd0 :
    ((hit_sound && !old_hit_sound && speed_count < 4'd12) ? speed_count + 1'b1 : speed_count);
assign qc = effective_speed[2];
assign qd = effective_speed[3];
always @(posedge clk7_159) old_hit_sound <= hit_sound;
always @(posedge clk7_159 or posedge rst_speed) begin
    if (rst_speed) speed_count <= 0;
    else speed_count <= effective_speed;
end

ls00 e1c(qc, qd, e1c_out);

wire g1d_to_h1a;
ls02 g1d(qc, qd, g1d_to_h1a);

wire h1a_out;
ls00 h1a(g1d_to_h1a, g1d_to_h1a, h1a_out);

wire h1d_to_h1c;
ls00 h1d(e1c_out, h1a_out, h1d_to_h1c);

wire h1c_to_h2b;
ls00 h1c(vreset, h1d_to_h1c, h1c_to_h2b);

wire h1b_to_h2a;
ls00 h1b(h1a_out, vreset, h1b_to_h2a);

// This falling edge happens at horizontal reset when the old
// h256 is high and the old vertical reset is low. Use those pre-edge values,
// so the vertical counter and hcounter can update on the same master edge.
wire g1c_fall = h_terminal && !hreset && !_h256 && !vreset;
reg h2b_out = 1'b0, h2a_to_h4a = 1'b0;
always @(posedge clk7_159 or negedge h1c_to_h2b) begin
    if (!h1c_to_h2b) h2b_out <= 1'b0;
    else if (g1c_fall) h2b_out <= move ? ~h2b_out : 1'b1;
end
always @(posedge clk7_159 or negedge h1b_to_h2a) begin
    if (!h1b_to_h2a) h2a_to_h4a <= 1'b0;
    else if (g1c_fall && h2b_out) h2a_to_h4a <= 1'b1;
end

ls00 h4a(h2b_out, h2a_to_h4a, move);

endmodule
