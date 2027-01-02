// SPDX-License-Identifier: MIT
// FES: exercise the counter wrap, player scoring and asynchronous reset.
`timescale 1ns/1ps
module behavior_tb;
  reg count_clk = 1, mr1 = 0, mr2 = 0;
  wire [3:0] count;
  ls93 counter(count_clk, 1'b0, mr1, mr2, count[0], count[1], count[2], count[3]);

  reg [7:0] dip = 0;
  reg hvid_n = 1, hblank = 0, attract_n = 1, left = 0, right = 1, reset = 0;
  wire miss_n, stop;
  wire [3:0] p1, p2;
  wire p1_tens, p1_tens_n, p2_tens, p2_tens_n;
  score_counters scores(dip, hvid_n, hblank, attract_n, left, right, reset, ~reset,
    miss_n, stop, p1[0], p1[1], p1[2], p1[3], p1_tens, p1_tens_n,
    p2[0], p2[1], p2[2], p2[3], p2_tens, p2_tens_n);

  task pulse_score(input integer side);
    // Leave both score clocks low while selecting the side.
    hblank=0; hvid_n=1; attract_n=1; left=(side==2); right=(side==1); #2;
    hvid_n=0; hblank=1; #2;
    hvid_n=1; #2;
    hblank=0; #2;
  endtask
  task check_score(input integer a, input integer b);
    if (p1 !== (a % 10) || p2 !== (b % 10) || p1_tens !== ((a / 10) % 2) ||
        p2_tens !== ((b / 10) % 2) || p1_tens_n !== ~p1_tens || p2_tens_n !== ~p2_tens)
      $fatal(1, "score mismatch: %0d/%0d got %b%h/%b%h", a,b,p1_tens,p1,p2_tens,p2);
  endtask
  integer i;
  initial begin
    mr1=1; mr2=1; reset=1; #2;
    if (count !== 0) $fatal(1,"counter did not asynchronously reset");
    check_score(0,0);
    mr1=0; mr2=0; reset=0; #2;
    for (i=1;i<=35;i=i+1) begin
      count_clk=0; #2;
      if (count !== (i % 16)) $fatal(1,"counter mismatch on cycle %0d: %h",i,count);
      count_clk=1; #2;
    end
    mr1=1; #2;
    if (count !== 3) $fatal(1,"partial reset changed the count");
    mr2=1; #2;
    if (count !== 0) $fatal(1,"combined reset did not clear the count");
    for (i=1;i<=11;i=i+1) begin pulse_score(1); check_score(i,0); end
    if (!stop) $fatal(1,"11-point mode did not stop at 11");
    reset=1; #2; check_score(0,0); reset=0; dip=1; #2;
    for (i=1;i<=15;i=i+1) begin
      pulse_score(2); check_score(0,i);
      if (i<15 && stop) $fatal(1,"15-point mode stopped early at %0d",i);
    end
    if (!stop) $fatal(1,"15-point mode did not stop at 15");
    reset=1; #2; check_score(0,0);
    $display("Pong counter and scoring behavior: PASS");
    $finish;
  end
endmodule
