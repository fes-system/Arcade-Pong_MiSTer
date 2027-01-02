// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module vball_tb;
  reg clk=0; always #5 clk=~clk;
  wire h1,h2,h4,h8,h16,h32,h64,h128,h256,nh256,hr,nhr,term,h4rise,h32toggle;
  wire hb,nhb,nhs,hsrise,hsfall;
  hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,nh256,hr,nhr,term,h4rise,h32toggle);
  hsync hs(clk,nhr,h16,h32,h64,h32toggle,hb,nhb,nhs,hsrise,hsfall);
  wire vb16,vb32,vb240,vbrise,nv,v;
  reg [3:0] data=0; reg blank_n=1;
  ball_vertical_counter dut(clk,hsrise,blank_n,data[0],data[1],data[2],data[3],vb16,vb32,vb240,vbrise,nv,v);
  wire hit_n, hit2_n, hit, hit1_n, score1, sync1, pads1;
  reg hvid_n=1, pad1=0, pad2=0;
  video hitlogic(1'b0,1'b1,1'b1,pad1,pad2,1'b0,hvid_n,nv,score1,sync1,pads1,hit_n,hit2_n,hit,hit1_n);
  wire q_ref,qn_ref,sc,hitsound,audio;
  ls74 sound_reference(vb240,1'b1,hit_n,1'b1,q_ref,qn_ref);
  sound sound_candidate(clk,1'b1,1'b0,1'b0,hit_n,vbrise,1'b1,v,1'b0,1'b1,1'b0,sc,hitsound,audio);
  integer samples=0,rises=0; reg before_v,predict;
  always @(negedge clk) begin
    before_v=vb240; predict=vbrise;
    if(predict && !hit_n) $fatal(1,"carry rise while pre-edge hit is active");
    #1;
    if(predict !== (!before_v && vb240)) $fatal(1,"carry prediction mismatch at sample %0d",samples);
    if(q_ref !== sound_candidate.c2a_q) $fatal(1,"sound state mismatch at sample %0d",samples);
    if(predict) rises=rises+1;
    samples=samples+1;
  end
  always @(posedge clk) begin
    if(samples % 250003 == 0) data=data+4'd3;
    if(samples % 31337 == 0) blank_n=~blank_n;
    if(samples % 97 == 0) hvid_n=~hvid_n;
    if(samples % 151 == 0) pad1=~pad1;
    if(samples % 263 == 0) pad2=~pad2;
  end
  initial begin
    repeat(5000000) @(negedge clk); #2;
    if(rises<10) $fatal(1,"insufficient carry transitions: %0d",rises);
    $display("PASS vball240 carry and sound-hit prediction samples=%0d rises=%0d",samples,rises); $finish;
  end
endmodule
