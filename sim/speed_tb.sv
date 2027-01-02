// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module speed_tb;
  reg clk=0, rst_speed=1, hit_sound=0, enabled=1;
  always #40 clk=~clk;
  wire h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise,h32toggle;
  hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise,h32toggle);
  wire [10:0] v;
  vcounter vc(clk,hr,hterm,v[0],v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],);
  reg [8:0] old_vcnt=0;
  reg old_vreset;
  always @(negedge hr or posedge old_vreset) begin
    if(old_vreset) old_vcnt<=0; else old_vcnt<=old_vcnt+1'b1;
  end
  always @(posedge hr) old_vreset<=old_vcnt==9'd261;
  wire old_move,new_move;
  reference_motion old_m(hn256,old_vreset,rst_speed,hit_sound,old_move);
  ball_horizontal_move new_m(clk,hr,hterm,hn256,v[10],rst_speed,hit_sound,new_move);
  integer samples=0,cycles=0,pulses=0,resets=0,saturated=0;
  always @(posedge clk) begin
    cycles=cycles+1; #4;
    if(enabled) begin
      if(cycles==3) rst_speed=0;
      if(cycles%251==5) begin hit_sound=1; pulses=pulses+1; end
      if(cycles%251==8) hit_sound=0;
      if(cycles%10007==31) begin rst_speed=1; resets=resets+1; end
      if(cycles%10007==34) rst_speed=0;
    end
  end
  always @(posedge clk or negedge clk) begin
    #1;
    begin
      if(new_m.effective_speed !== {old_m.f1.q3,old_m.f1.q2,old_m.f1.q1,old_m.f1.q0})
        $fatal(1,"speed mismatch sample=%0d h=%0d v=%0d hit=%b reset=%b old=%0d new=%0d",samples,hc.hcnt,vc.vcnt,hit_sound,rst_speed,{old_m.f1.q3,old_m.f1.q2,old_m.f1.q1,old_m.f1.q0},new_m.effective_speed);
      if(samples > 300000 && (new_m.h2b_out !== old_m.h2b.q || new_m.h2a_to_h4a !== old_m.h2a.q || new_move !== old_move))
        $fatal(1,"motion mismatch sample=%0d h=%0d v=%0d",samples,hc.hcnt,vc.vcnt);
      if(new_m.effective_speed==12) saturated=saturated+1;
      samples=samples+1;
    end
  end
  initial begin
    repeat(2000000) @(posedge clk); #10;
    if(pulses<7000 || resets<150 || saturated<1000) $fatal(1,"insufficient coverage %0d/%0d/%0d",pulses,resets,saturated);
    $display("PASS speed with held pulses samples=%0d pulses=%0d resets=%0d saturated_samples=%0d",samples,pulses,resets,saturated);
    $finish;
  end
endmodule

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
