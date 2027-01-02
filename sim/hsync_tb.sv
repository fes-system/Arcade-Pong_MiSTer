// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module hsync_tb;
  reg clk=0;
  always #40 clk=~clk;
  wire h1,h2,h4,h8,h16,h32,h64,h128,h256,nh256,hr,nhr,term,h4rise,h32toggle;
  wire hb,nhb,nhs,rise,fall;
  hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,nh256,hr,nhr,term,h4rise,h32toggle);
  hsync hs(clk,nhr,h16,h32,h64,h32toggle,hb,nhb,nhs,rise,fall);
  reg [7:0] position=11;
  wire ob,oc,od,ov,nb,nc,nd,nv;
  ref_paddle original(position,nhs,1'b0,ob,oc,od,ov);
  paddle changed(clk,rise,fall,position,1'b0,nb,nc,nd,nv);
  integer samples=0,rises=0,falls=0,loads=0;
  reg before_sync, pred_rise, pred_fall, counter_empty, last_sync=1'b1, valid=0;
  always @(negedge nhs) begin
    #1; position=position+8'd37;
  end
  always @(negedge clk) begin
    before_sync=nhs; pred_rise=rise; pred_fall=fall; counter_empty=(original.counter==9'd0);
    #2;
    if (pred_rise !== (!before_sync && nhs) || pred_fall !== (before_sync && !nhs))
      $fatal(1,"incorrect hsync prediction sample=%0d h=%0d before=%b after=%b pred=%b%b",samples,hc.hcnt,before_sync,nhs,pred_rise,pred_fall);
    if (pred_rise) rises=rises+1;
    if (pred_fall) begin
      falls=falls+1;
      if (counter_empty) loads=loads+1;
    end
    last_sync=nhs; valid=1; samples=samples+1;
  end
  always @(posedge clk) begin
    #2;
    if (valid && nhs !== last_sync)
      $fatal(1,"unexpected hsync transition between negedges sample=%0d h=%0d",samples,hc.hcnt);
    if (samples > 2 && ({original.counter,original.trigger,original.a8_9.q3,original.a8_9.q2,original.a8_9.q1,original.a8_9.q0,ob,oc,od,ov} !==
                        {changed.counter,changed.trigger,changed.paddle_count,nb,nc,nd,nv}))
      $fatal(1,"paddle boundary differs sample=%0d h=%0d pos=%0d old_count=%0d new_count=%0d old_trigger=%b new_trigger=%b old_paddle=%h new_paddle=%h",samples,hc.hcnt,position,original.counter,changed.counter,original.trigger,changed.trigger,{original.a8_9.q3,original.a8_9.q2,original.a8_9.q1,original.a8_9.q0},changed.paddle_count);
  end
  initial begin
    repeat(2000000) @(negedge clk);
    #10;
    if (rises<4000 || falls<4000 || loads<10) $fatal(1,"insufficient coverage rises=%0d falls=%0d paddle-loads=%0d",rises,falls,loads);
    $display("PASS hsync prediction and post-edge paddle changes samples=%0d rises=%0d falls=%0d paddle-loads=%0d",samples,rises,falls,loads);
    $finish;
  end
endmodule
