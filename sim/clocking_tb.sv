// SPDX-License-Identifier: MIT
// Compare the original event-clock circuits with the master-clock versions.
`timescale 1ns/1ps
module clocking_tb;
  reg clk=0, attract_n=1, hit_sound=0, rst_speed=1;
  always #5 clk=~clk;
  wire h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise;
  hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise,);

  // Reference vertical counter from before the clock-enable conversion.
  reg [8:0] old_vcnt=0;
  reg old_vreset;
  always @(negedge hr or posedge old_vreset) begin
    if (old_vreset) old_vcnt <= 0;
    else old_vcnt <= old_vcnt+1'b1;
  end
  always @(posedge hr) old_vreset <= old_vcnt == 9'd261;
  wire [10:0] v;
  vcounter new_v(clk,hr,hterm,v[0],v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],);

  // The old H3A is clocked by h4; the new one uses its pre-edge enable.
  wire old_h3a, old_h3a_n;
  ls74 old_h3(h4,h128,1'b1,attract_n,old_h3a,old_h3a_n);
  wire b1,c1,d1,pad1,b2,c2,d2,pad2;
  paddles new_pad(clk,h4_rise,8'd0,8'd0,1'b0,1'b0,1'b1,attract_n,h128,h256,hn256,
                  b1,c1,d1,pad1,b2,c2,d2,pad2);

  wire old_move,new_move;
  reference_motion old_m(hn256,old_vreset,rst_speed,hit_sound,old_move);
  ball_horizontal_move new_m(clk,hr,hterm,hn256,v[10],rst_speed,hit_sound,new_move);

  integer samples=0, vertical_reset_samples=0;
  always @(posedge clk or negedge clk) begin
    #1;
    if (new_v.vcnt !== old_vcnt || v[10] !== old_vreset)
      $fatal(1,"vertical counter mismatch at %0d",samples);
    if (new_pad.h3a_q !== old_h3a)
      $fatal(1,"H3A mismatch at %0d",samples);
    if (new_m.effective_speed !== {old_m.f1.q3,old_m.f1.q2,old_m.f1.q1,old_m.f1.q0})
      $fatal(1,"speed counter mismatch at %0d",samples);
    if (new_m.h2b_out !== old_m.h2b.q || new_m.h2a_to_h4a !== old_m.h2a.q || new_move !== old_move)
      $fatal(1,"horizontal motion mismatch at %0d h=%0d v=%0d",samples,hc.hcnt,old_vcnt);
    if (old_vreset) vertical_reset_samples=vertical_reset_samples+1;
    samples=samples+1;
  end
  initial begin
    #27 rst_speed=0;
    repeat (30) begin
      repeat (40000) @(negedge clk);
      #2 rst_speed=1; #7 rst_speed=0;
    end
  end
  initial begin
    repeat (500) begin
      repeat (997) @(negedge clk);
      #2 hit_sound=~hit_sound;
    end
  end
  initial begin
    repeat (10000) #37 attract_n=~attract_n;
  end
  initial begin
    repeat (2000000) @(negedge clk);
    if (vertical_reset_samples < 10) $fatal(1,"vertical reset was not exercised");
    $display("Pong clock behavior: PASS (%0d half-clock comparisons)",samples);
    $finish;
  end
endmodule

// Original horizontal motion circuit before replacing the derived g1c clock.
module reference_motion(input wire _h256, vreset, rst_speed, hit_sound, output wire move);
  wire e1c_out,e1d_to_f1,unused0,unused1,qc,qd;
  ls00 e1d(e1c_out,hit_sound,e1d_to_f1);
  ls93 f1(e1d_to_f1,1'b0,rst_speed,rst_speed,unused0,unused1,qc,qd);
  ls00 e1c(qc,qd,e1c_out);
  wire g1d_to_h1a,h1a_out,h1d_to_h1c,h1c_to_h2b,h1b_to_h2a,g1c_out;
  ls02 g1d(qc,qd,g1d_to_h1a);
  ls00 h1a(g1d_to_h1a,g1d_to_h1a,h1a_out);
  ls00 h1d(e1c_out,h1a_out,h1d_to_h1c);
  ls00 h1c(vreset,h1d_to_h1c,h1c_to_h2b);
  ls00 h1b(h1a_out,vreset,h1b_to_h2a);
  ls02 g1c(_h256,vreset,g1c_out);
  wire h2b_out,h2b_n,h2a_out,h2a_n;
  ls107 h2b(g1c_out,h1c_to_h2b,1'b1,move,h2b_out,h2b_n);
  ls107 h2a(g1c_out,h1b_to_h2a,h2b_out,1'b0,h2a_out,h2a_n);
  ls00 h4a(h2b_out,h2a_out,move);
endmodule
