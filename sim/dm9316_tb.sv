// SPDX-License-Identifier: MIT
// Compare the original 9316 with the master-clock-enabled version.
`timescale 1ns/1ps
module dm9316_tb;
 reg clk=0, clr_n=1;
 reg [31:0] random_state=32'h29e31c47;
 always #5 clk=~clk;
 wire h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise;
 hcounter hc(clk,h1,h2,h4,h8,h16,h32,h64,h128,h256,hn256,hr,hnr,hterm,h4_rise);
 wire hblank,hnblank,hs_n;
 hsync hs(clk,hnr,h16,h32,h64,hblank,hnblank,hs_n);
 reg old_hs=1;
 always @(posedge clk) old_hs<=hs_n;
 wire ce=hs_n && !old_hs;
 wire [4:0] reference,candidate;
 dm9316 old_counter(hs_n,clr_n,random_state[0],random_state[1],random_state[2],random_state[3],
                   random_state[4],random_state[5],random_state[6],reference[0],reference[1],reference[2],reference[3],reference[4]);
 dm9316_ce new_counter(clk,ce,clr_n,random_state[0],random_state[1],random_state[2],random_state[3],
                     random_state[4],random_state[5],random_state[6],candidate[0],candidate[1],candidate[2],candidate[3],candidate[4]);
 integer samples=0,events=0;
 always @(posedge clk) begin
   if(ce) events=events+1;
   #1;
   if(reference !== candidate)
     $fatal(1,"9316 mismatch sample=%0d h=%0d old=%b new=%b",samples,hc.hcnt,reference,candidate);
   samples=samples+1;
   random_state={random_state[30:0],random_state[31]^random_state[21]^random_state[1]^random_state[0]};
   if(samples % 997 == 0) clr_n=0;
   if(samples % 997 == 5) clr_n=1;
 end
 initial begin
   repeat(1000000) @(negedge clk);
   if(events < 1000) $fatal(1,"not enough hsync edges: %0d",events);
   $display("9316 clock-enable behavior: PASS (%0d pixel comparisons, %0d hsync edges)",samples,events);
   $finish;
 end
endmodule
