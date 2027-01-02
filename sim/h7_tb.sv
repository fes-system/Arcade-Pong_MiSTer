// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module h7_tb;
  reg clk=0, aa=0,ba=0,hblank_n=1,attract_n=1,serve=1;
  always #5 clk=~clk;
  wire old_video,new_video;
  ref_ball_horizontal_video old(aa,ba,hblank_n,clk,attract_n,serve,old_video);
  ball_horizontal_video candidate(aa,ba,hblank_n,clk,attract_n,serve,new_video);
  integer samples=0,falls=0;
  always @(negedge old.h7_carry) falls=falls+1;
  always @(negedge clk) begin
    if(samples%5003==0) attract_n=1;
    if(samples%5003==3) attract_n=0;
    if(samples%37==0) aa=~aa;
    if(samples%53==0) ba=~ba;
    hblank_n=(samples%19)!=0;
  end
  always @(posedge clk) begin
    #1;
    if({old.g6b.q,old_video,old.h7_carry,old.g7_carry} !==
       {candidate.g6b_out,new_video,candidate.h7_carry,candidate.g7_carry})
      $fatal(1,"horizontal ball mismatch sample=%0d old=%b%b%b%b new=%b%b%b%b",samples,old.g6b.q,old_video,old.h7_carry,old.g7_carry,candidate.g6b_out,new_video,candidate.h7_carry,candidate.g7_carry);
    samples=samples+1;
  end
  initial begin
    repeat(1000000) @(negedge clk); #2;
    if(falls<1000) $fatal(1,"insufficient carry falls: %0d",falls);
    $display("PASS horizontal ball component samples=%0d carry_falls=%0d",samples,falls); $finish;
  end
endmodule
