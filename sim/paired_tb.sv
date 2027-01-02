// SPDX-License-Identifier: MIT
// Paired full-board comparison against the pre-clock-conversion port.
`timescale 1ns/1ps
module paired_tb;
  reg clk7=0, coin=0;
  reg [7:0] pad1=8'd128, pad2=8'd128;
  always #40 clk7=~clk7;
  wire [12:0] o,n;
  wire [3:0] or_,og,ob,nr,ng,nb;
  ref_pong old(.clk7_159(clk7),.coin_sw(coin),.dip_sw(8'd0),.paddle1_vpos(pad1),.paddle2_vpos(pad2),
    .net(o[0]),._hsync(o[1]),._vsync(o[2]),.sync_2_2k(o[3]),.pads_net_1k(o[4]),.score_1_2k(o[5]),
    .sound_out(o[6]),.hsync(o[7]),.vsync(o[8]),.hblank(o[9]),.vblank(o[10]),.r(or_),.g(og),.b(ob));
  pong candidate(.clk7_159(clk7),.coin_sw(coin),.dip_sw(8'd0),.paddle1_vpos(pad1),.paddle2_vpos(pad2),
    .net(n[0]),._hsync(n[1]),._vsync(n[2]),.sync_2_2k(n[3]),.pads_net_1k(n[4]),.score_1_2k(n[5]),
    .sound_out(n[6]),.hsync(n[7]),.vsync(n[8]),.hblank(n[9]),.vblank(n[10]),.r(nr),.g(ng),.b(nb));
  integer samples=0,frames=0,ball_y=999,last_y=128,target=128;
  integer old_hits1=0, old_hits2=0, new_hits1=0, new_hits2=0;
  time last_hit_sound_rise=0;
  integer sound_spans=0, carry_edges=0;
  always @(posedge old.hit_sound) if(samples>100) begin
    if (!old.h128 || !(old.pad1 || old.pad2))
      $fatal(1,"sound hit rose outside a paddle region at h=%0d",old.hc.hcnt);
    last_hit_sound_rise=$time;
  end
  always @(negedge old.hit_sound) if(last_hit_sound_rise!=0) begin
    if (($time-last_hit_sound_rise) < 160)
      $fatal(1,"sound hit was high for less than two master cycles");
    sound_spans=sound_spans+1; last_hit_sound_rise=0;
  end
  always @(posedge old.vball240) if(samples>100) begin
    if(old.hc.hcnt != 64) $fatal(1,"ball carry rose away from hsync at h=%0d",old.hc.hcnt);
    carry_edges=carry_edges+1;
  end
  always @(negedge old._hit1) old_hits1=old_hits1+1;
  always @(negedge old._hit2) old_hits2=old_hits2+1;
  always @(negedge candidate._hit1) new_hits1=new_hits1+1;
  always @(negedge candidate._hit2) new_hits2=new_hits2+1;
  always @(posedge o[8]) begin
    frames=frames+1;
    if(ball_y<255) begin
      target=ball_y-15+(ball_y-last_y);
      if(target<0) target=0;
      if(target>255) target=255;
      pad1=target[7:0]; pad2=target[7:0]; last_y=ball_y;
    end
    ball_y=999;
  end
  always @(posedge clk7) begin
    #10;
    if(!old._vvid && !o[10] && old.vc.vcnt<ball_y) ball_y=old.vc.vcnt;
    if (old.hc.rst !== candidate.hc.rst) $fatal(1,"STATE hc.rst sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.hc.rst,candidate.hc.rst);
    if (old.vc.rst !== candidate.vc.rst) $fatal(1,"STATE vc.rst sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.vc.rst,candidate.vc.rst);
    if (old.hs.h5bc.val !== candidate.hs.h5bc.val) $fatal(1,"STATE hs.h5bc.val sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.hs.h5bc.val,candidate.hs.h5bc.val);
    if (old.vs.f5cd.val !== candidate.vs.f5cd.val) $fatal(1,"STATE vs.f5cd.val sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.vs.f5cd.val,candidate.vs.f5cd.val);
    if (old.n.f3b.q !== candidate.n.f3b.q) $fatal(1,"STATE n.f3b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.n.f3b.q,candidate.n.f3b.q);
    if (old.snd.g4.counter !== candidate.snd.g4.counter) $fatal(1,"STATE snd.g4.counter sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.snd.g4.counter,candidate.snd.g4.counter);
    if (old.snd.g4.out !== candidate.snd.g4.out) $fatal(1,"STATE snd.g4.out sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.snd.g4.out,candidate.snd.g4.out);
    if (old.snd.c2a.q !== candidate.snd.c2a_q) $fatal(1,"STATE snd.c2a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.snd.c2a.q,candidate.snd.c2a_q);
    if (old.snd.f3a.q !== candidate.snd.f3a_q) $fatal(1,"STATE snd.f3a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.snd.f3a.q,candidate.snd.f3a_q);
    if (old.game_control.f4.counter !== candidate.game_control.f4.counter) $fatal(1,"STATE game_control.f4.counter sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.f4.counter,candidate.game_control.f4.counter);
    if (old.game_control.f4.out !== candidate.game_control.f4.out) $fatal(1,"STATE game_control.f4.out sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.f4.out,candidate.game_control.f4.out);
    if (old.game_control.b5b.q !== candidate.game_control.b5b.q) $fatal(1,"STATE game_control.b5b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.b5b.q,candidate.game_control.b5b.q);
    if (old.game_control.running !== candidate.game_control.running) $fatal(1,"STATE game_control.running sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.running,candidate.game_control.running);
    if (old.game_control.coin_sw_old !== candidate.game_control.coin_sw_old) $fatal(1,"STATE game_control.coin_sw_old sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.coin_sw_old,candidate.game_control.coin_sw_old);
    if (old.game_control.stop_g_old !== candidate.game_control.stop_g_old) $fatal(1,"STATE game_control.stop_g_old sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.game_control.stop_g_old,candidate.game_control.stop_g_old);
    if (old.paddles.h3a.q !== candidate.paddles.h3a_q) $fatal(1,"STATE paddles.h3a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.paddles.h3a.q,candidate.paddles.h3a_q);
    if (old.paddles.p1.counter !== candidate.paddles.p1.counter) $fatal(1,"STATE paddles.p1.counter sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.paddles.p1.counter,candidate.paddles.p1.counter);
    if (old.paddles.p2.counter !== candidate.paddles.p2.counter) $fatal(1,"STATE paddles.p2.counter sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.paddles.p2.counter,candidate.paddles.p2.counter);
    if (old.paddles.p1.trigger !== candidate.paddles.p1.trigger) $fatal(1,"STATE paddles.p1.trigger sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.paddles.p1.trigger,candidate.paddles.p1.trigger);
    if (old.paddles.p2.trigger !== candidate.paddles.p2.trigger) $fatal(1,"STATE paddles.p2.trigger sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.paddles.p2.trigger,candidate.paddles.p2.trigger);
    if (old.bal_hor.ball_hor_mov.h2a.q !== candidate.bal_hor.ball_hor_mov.h2a_to_h4a) $fatal(1,"STATE bal_hor.ball_hor_mov.h2a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_mov.h2a.q,candidate.bal_hor.ball_hor_mov.h2a_to_h4a);
    if (old.bal_hor.ball_hor_mov.h2b.q !== candidate.bal_hor.ball_hor_mov.h2b_out) $fatal(1,"STATE bal_hor.ball_hor_mov.h2b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_mov.h2b.q,candidate.bal_hor.ball_hor_mov.h2b_out);
    if (old.bal_hor.ball_hor_dir.h3b.q !== candidate.bal_hor.ball_hor_dir.h3b.q) $fatal(1,"STATE bal_hor.ball_hor_dir.h3b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_dir.h3b.q,candidate.bal_hor.ball_hor_dir.h3b.q);
    if (old.bal_hor.ball_hor_video.g6b.q !== candidate.bal_hor.ball_hor_video.g6b.q) $fatal(1,"STATE bal_hor.ball_hor_video.g6b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.g6b.q,candidate.bal_hor.ball_hor_video.g6b.q);
    if (old.bal_ver.bal_vert_move.b5a.q !== candidate.bal_ver.bal_vert_move.b5a.q) $fatal(1,"STATE bal_ver.bal_vert_move.b5a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert_move.b5a.q,candidate.bal_ver.bal_vert_move.b5a.q);
    if (old.bal_ver.bal_vert_move.a5a.q !== candidate.bal_ver.bal_vert_move.a5a.q) $fatal(1,"STATE bal_ver.bal_vert_move.a5a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert_move.a5a.q,candidate.bal_ver.bal_vert_move.a5a.q);
    if (old.bal_ver.bal_vert_move.a5b.q !== candidate.bal_ver.bal_vert_move.a5b.q) $fatal(1,"STATE bal_ver.bal_vert_move.a5b.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert_move.a5b.q,candidate.bal_ver.bal_vert_move.a5b.q);
    if (old.bal_ver.bal_vert_move.a2a.q !== candidate.bal_ver.bal_vert_move.a2a_q) $fatal(1,"STATE bal_ver.bal_vert_move.a2a.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert_move.a2a.q,candidate.bal_ver.bal_vert_move.a2a_q);
    if (old.bal_hor.ball_hor_video.g7.ff1.q !== candidate.bal_hor.ball_hor_video.g7.ff1.q) $fatal(1,"STATE bal_hor.ball_hor_video.g7.ff1.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.g7.ff1.q,candidate.bal_hor.ball_hor_video.g7.ff1.q);
    if (old.bal_hor.ball_hor_video.g7.ff2.q !== candidate.bal_hor.ball_hor_video.g7.ff2.q) $fatal(1,"STATE bal_hor.ball_hor_video.g7.ff2.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.g7.ff2.q,candidate.bal_hor.ball_hor_video.g7.ff2.q);
    if (old.bal_hor.ball_hor_video.g7.ff3.q !== candidate.bal_hor.ball_hor_video.g7.ff3.q) $fatal(1,"STATE bal_hor.ball_hor_video.g7.ff3.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.g7.ff3.q,candidate.bal_hor.ball_hor_video.g7.ff3.q);
    if (old.bal_hor.ball_hor_video.g7.ff4.q !== candidate.bal_hor.ball_hor_video.g7.ff4.q) $fatal(1,"STATE bal_hor.ball_hor_video.g7.ff4.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.g7.ff4.q,candidate.bal_hor.ball_hor_video.g7.ff4.q);
    if (old.bal_hor.ball_hor_video.h7.ff1.q !== candidate.bal_hor.ball_hor_video.h7.ff1.q) $fatal(1,"STATE bal_hor.ball_hor_video.h7.ff1.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.h7.ff1.q,candidate.bal_hor.ball_hor_video.h7.ff1.q);
    if (old.bal_hor.ball_hor_video.h7.ff2.q !== candidate.bal_hor.ball_hor_video.h7.ff2.q) $fatal(1,"STATE bal_hor.ball_hor_video.h7.ff2.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.h7.ff2.q,candidate.bal_hor.ball_hor_video.h7.ff2.q);
    if (old.bal_hor.ball_hor_video.h7.ff3.q !== candidate.bal_hor.ball_hor_video.h7.ff3.q) $fatal(1,"STATE bal_hor.ball_hor_video.h7.ff3.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.h7.ff3.q,candidate.bal_hor.ball_hor_video.h7.ff3.q);
    if (old.bal_hor.ball_hor_video.h7.ff4.q !== candidate.bal_hor.ball_hor_video.h7.ff4.q) $fatal(1,"STATE bal_hor.ball_hor_video.h7.ff4.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_hor.ball_hor_video.h7.ff4.q,candidate.bal_hor.ball_hor_video.h7.ff4.q);
    if (old.bal_ver.bal_vert.b3.ff1.q !== candidate.bal_ver.bal_vert.b3.q[0]) $fatal(1,"STATE bal_ver.bal_vert.b3.ff1.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.b3.ff1.q,candidate.bal_ver.bal_vert.b3.q[0]);
    if (old.bal_ver.bal_vert.b3.ff2.q !== candidate.bal_ver.bal_vert.b3.q[1]) $fatal(1,"STATE bal_ver.bal_vert.b3.ff2.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.b3.ff2.q,candidate.bal_ver.bal_vert.b3.q[1]);
    if (old.bal_ver.bal_vert.b3.ff3.q !== candidate.bal_ver.bal_vert.b3.q[2]) $fatal(1,"STATE bal_ver.bal_vert.b3.ff3.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.b3.ff3.q,candidate.bal_ver.bal_vert.b3.q[2]);
    if (old.bal_ver.bal_vert.b3.ff4.q !== candidate.bal_ver.bal_vert.b3.q[3]) $fatal(1,"STATE bal_ver.bal_vert.b3.ff4.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.b3.ff4.q,candidate.bal_ver.bal_vert.b3.q[3]);
    if (old.bal_ver.bal_vert.a3.ff1.q !== candidate.bal_ver.bal_vert.a3.q[0]) $fatal(1,"STATE bal_ver.bal_vert.a3.ff1.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.a3.ff1.q,candidate.bal_ver.bal_vert.a3.q[0]);
    if (old.bal_ver.bal_vert.a3.ff2.q !== candidate.bal_ver.bal_vert.a3.q[1]) $fatal(1,"STATE bal_ver.bal_vert.a3.ff2.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.a3.ff2.q,candidate.bal_ver.bal_vert.a3.q[1]);
    if (old.bal_ver.bal_vert.a3.ff3.q !== candidate.bal_ver.bal_vert.a3.q[2]) $fatal(1,"STATE bal_ver.bal_vert.a3.ff3.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.a3.ff3.q,candidate.bal_ver.bal_vert.a3.q[2]);
    if (old.bal_ver.bal_vert.a3.ff4.q !== candidate.bal_ver.bal_vert.a3.q[3]) $fatal(1,"STATE bal_ver.bal_vert.a3.ff4.q sample=%0d frame=%0d h=%0d v=%0d old=%h candidate=%h",samples,frames,old.hc.hcnt,old.vc.vcnt,old.bal_ver.bal_vert.a3.ff4.q,candidate.bal_ver.bal_vert.a3.q[3]);
    if ({o[10:0],or_,og,ob,old.hc.hcnt,old.vc.vcnt,old.pad1,old.pad2,old.b1,old.c1,old.d1,old.b2,old.c2,old.d2,
         old._hvid,old._vvid,old.left,old.right,old.attract,old.serve,old._hit1,old._hit2,old.sc,old._miss,old.stop_g,
         old.s.s1a,old.s.s1b,old.s.s1c,old.s.s1d,old.s.s1e,old.s.s2a,old.s.s2b,old.s.s2c,old.s.s2d,old.s.s2e,
         old.bal_hor.ball_hor_mov.f1.q0,old.bal_hor.ball_hor_mov.f1.q1,old.bal_hor.ball_hor_mov.f1.q2,old.bal_hor.ball_hor_mov.f1.q3,
         old.paddles.p1.a8_9.q0,old.paddles.p1.a8_9.q1,old.paddles.p1.a8_9.q2,old.paddles.p1.a8_9.q3,
         old.paddles.p2.a8_9.q0,old.paddles.p2.a8_9.q1,old.paddles.p2.a8_9.q2,old.paddles.p2.a8_9.q3}
      !==
        {n[10:0],nr,ng,nb,candidate.hc.hcnt,candidate.vc.vcnt,candidate.pad1,candidate.pad2,candidate.b1,candidate.c1,candidate.d1,candidate.b2,candidate.c2,candidate.d2,
         candidate._hvid,candidate._vvid,candidate.left,candidate.right,candidate.attract,candidate.serve,candidate._hit1,candidate._hit2,candidate.sc,candidate._miss,candidate.stop_g,
         candidate.s.s1a,candidate.s.s1b,candidate.s.s1c,candidate.s.s1d,candidate.s.s1e,candidate.s.s2a,candidate.s.s2b,candidate.s.s2c,candidate.s.s2d,candidate.s.s2e,
         candidate.bal_hor.ball_hor_mov.effective_speed[0],candidate.bal_hor.ball_hor_mov.effective_speed[1],candidate.bal_hor.ball_hor_mov.effective_speed[2],candidate.bal_hor.ball_hor_mov.effective_speed[3],
         candidate.paddles.p1.paddle_count[0],candidate.paddles.p1.paddle_count[1],candidate.paddles.p1.paddle_count[2],candidate.paddles.p1.paddle_count[3],
         candidate.paddles.p2.paddle_count[0],candidate.paddles.p2.paddle_count[1],candidate.paddles.p2.paddle_count[2],candidate.paddles.p2.paddle_count[3]}) begin
       $display("FIRST DIFFERENCE sample=%0d frame=%0d old_h=%0d new_h=%0d old_v=%0d new_v=%0d old_vreset=%b new_vreset=%b",samples,frames,old.hc.hcnt,candidate.hc.hcnt,old.vc.vcnt,candidate.vc.vcnt,old.vc.vreset,candidate.vc.vreset);
       $display("old output=%b rgb=%h%h%h new output=%b rgb=%h%h%h",o[10:0],or_,og,ob,n[10:0],nr,ng,nb);
       $display("old pad=%b%b hit=%b%b ball=%b%b dir=%b%b attract=%b serve=%b score=%b%b%b%b%b/%b%b%b%b%b",old.pad1,old.pad2,old._hit1,old._hit2,old._hvid,old._vvid,old.left,old.right,old.attract,old.serve,old.s.s1e,old.s.s1d,old.s.s1c,old.s.s1b,old.s.s1a,old.s.s2e,old.s.s2d,old.s.s2c,old.s.s2b,old.s.s2a);
       $display("new pad=%b%b hit=%b%b ball=%b%b dir=%b%b attract=%b serve=%b score=%b%b%b%b%b/%b%b%b%b%b",candidate.pad1,candidate.pad2,candidate._hit1,candidate._hit2,candidate._hvid,candidate._vvid,candidate.left,candidate.right,candidate.attract,candidate.serve,candidate.s.s1e,candidate.s.s1d,candidate.s.s1c,candidate.s.s1b,candidate.s.s1a,candidate.s.s2e,candidate.s.s2d,candidate.s.s2c,candidate.s.s2b,candidate.s.s2a);
       $display("speed old=%0d new=%0d hit old=%b new=%b rst old=%b new=%b",{old.bal_hor.ball_hor_mov.f1.q3,old.bal_hor.ball_hor_mov.f1.q2,old.bal_hor.ball_hor_mov.f1.q1,old.bal_hor.ball_hor_mov.f1.q0},candidate.bal_hor.ball_hor_mov.effective_speed,old.hit_sound,candidate.hit_sound,old.rst_speed,candidate.rst_speed);
       $fatal(1,"full-board divergence");
    end
    samples=samples+1;
  end
  initial begin
    repeat(200) @(negedge clk7); #1; coin=1;
    repeat(2500) @(negedge clk7); #1; coin=0;
    repeat(30000000) @(negedge clk7);
    repeat(30000000) @(negedge clk7);
    repeat(30000000) @(negedge clk7); #20;
    if (old_hits1 != new_hits1 || old_hits2 != new_hits2 || old_hits1 < 10 || old_hits2 < 10)
      $fatal(1,"collision counts old=%0d/%0d new=%0d/%0d",old_hits1,old_hits2,new_hits1,new_hits2);
    if(sound_spans<5 || carry_edges<8) $fatal(1,"insufficient speed geometry coverage spans=%0d carries=%0d",sound_spans,carry_edges);
    $display("PASS speed geometry sound_spans=%0d carry_edges=%0d",sound_spans,carry_edges);
    $display("PASS paired full-board samples=%0d frames=%0d collisions old=%0d/%0d new=%0d/%0d",samples,frames,old_hits1,old_hits2,new_hits1,new_hits2); $finish;
  end
endmodule
