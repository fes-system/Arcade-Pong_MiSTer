// SPDX-License-Identifier: MIT
// Compare vblank-driven state with the original 74LS107 event-clock model.
`timescale 1ns/1ps
module vblank_tb;
  reg clk=0, vvid=0, hit_n=1, serve_n=1;
  always #5 clk=~clk;
  wire h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise;
  hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise,);
  wire [10:0] v;
  vcounter vc(clk,hr,hterm,v[0],v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],);
  wire vblank,vblank_n,vs_n,vblank_fall;
  vsync vs(clk,v[10],v[2],v[3],v[4],vblank,vblank_n,vs_n,vblank_fall);
  wire old_audio,old_audio_n,old_direction,old_direction_n;
  ls107 old_f3(vblank,serve_n,vvid,~vvid,old_audio,old_audio_n);
  ls107 old_a2(vblank,hit_n,vvid,vvid,old_direction,old_direction_n);
  wire sc,hit_sound,sound_out,ab,bb,cb,db;
  sound new_audio(clk,1'b1,1'b0,1'b0,hit_n,1'b0,serve_n,vvid,1'b0,1'b1,vblank_fall,sc,hit_sound,sound_out);
  ball_vertical_move new_move(clk,vblank_fall,vvid,hit_n,1'b0,hn256,1'b0,h256,1'b0,1'b0,1'b0,1'b0,1'b0,~hit_n,ab,bb,cb,db);
  integer samples=0,falls=0;
  always @(posedge clk) if (vblank_fall) falls=falls+1;
  always @(posedge clk or negedge clk) begin
    #1;
    if (new_audio.f3a_q !== old_audio || new_move.a2a_q !== old_direction)
      $fatal(1,"vblank state mismatch at sample %0d, line %0d",samples,vc.vcnt);
    samples=samples+1;
  end
  initial begin
    repeat (1000) begin
      repeat (997) @(negedge clk);
      #2 vvid=~vvid;
    end
  end
  initial begin
    repeat (200) begin
      repeat (7777) @(negedge clk);
      #2 hit_n=0; serve_n=0; #10 hit_n=1; serve_n=1;
    end
  end
  initial begin
    repeat (2000000) @(negedge clk);
    if (falls < 10) $fatal(1,"vblank falling edge was not exercised");
    $display("Pong vblank behavior: PASS (%0d half-clock comparisons, %0d blank transitions)",samples,falls);
    $finish;
  end
endmodule
