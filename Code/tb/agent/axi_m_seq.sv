`timescale 1ns / 1ps

`ifndef SEQUENCE
`define SEQUENCE

import uvm_pkg::*;
`include "uvm_macros.svh"


// ============================================================
// TP2: Reset Verification Sequence
// ============================================================
class axi_tp2_reset_Sequence #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_tp2_reset_Sequence#(WIDTH, SIZE))

  function new(string name = "axi_tp2_reset_Sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW      == 0;
      req.AWLEN   == 0;
      req.AWBURST == 2'b01;
      req.AWADDR  == 32'h00000010;
      req.WDATA   == 32'hDEADBEEF;
      req.WSTRB   == 4'hF;
    })
    $display("RESET_SEQ: Sent write before reset AWADDR=0x10 WDATA=0xDEADBEEF");
  endtask

endclass


// ============================================================
// TP3: Write Strobe Validation Sequence
// ============================================================
class axi_tp3_wstrb_Sequence #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_tp3_wstrb_Sequence#(WIDTH, SIZE))

  function new(string name = "axi_tp3_wstrb_Sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h00000020;
      req.WDATA  == 32'hAABBCCDD;
      req.WSTRB  == 4'b0001;
    })
    $display("WSTRB_SEQ: Pattern1 WSTRB=0001 WDATA=0xAABBCCDD addr=0x20");

    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h00000024;
      req.WDATA  == 32'h11223344;
      req.WSTRB  == 4'b0010;
    })
    $display("WSTRB_SEQ: Pattern2 WSTRB=0010 WDATA=0x11223344 addr=0x24");

    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h00000028;
      req.WDATA  == 32'hFFFF0000;
      req.WSTRB  == 4'b1100;
    })
    $display("WSTRB_SEQ: Pattern3 WSTRB=1100 WDATA=0xFFFF0000 addr=0x28");

    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h0000002C;
      req.WDATA  == 32'h12345678;
      req.WSTRB  == 4'b1111;
    })
    $display("WSTRB_SEQ: Pattern4 WSTRB=1111 WDATA=0x12345678 addr=0x2C");
  endtask

endclass


// ============================================================
// TP4: AXI Handshake Check Sequence
// ============================================================
class axi_tp4_handshake_Sequence #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_tp4_handshake_Sequence#(WIDTH, SIZE))

  function new(string name = "axi_tp4_handshake_Sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h00000040;
      req.WDATA  == 32'hCAFEBABE;
      req.WSTRB  == 4'hF;
    })
    $display("HANDSHAKE_SEQ: Write done - AW/W/B channels verified addr=0x40");

    `uvm_create(req)
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.AWADDR == 32'h00000044;
      req.WDATA  == 32'hBEEFCAFE;
      req.WSTRB  == 4'hF;
    })
    $display("HANDSHAKE_SEQ: Write done - AW/W/B channels verified addr=0x44");
  endtask

endclass


// ============================================================
// TP5: Random and Stress Testing Sequence
// ============================================================
class axi_tp5_stress_Sequence #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_tp5_stress_Sequence#(WIDTH, SIZE))

  int num_transactions = 5;

  function new(string name = "axi_tp5_stress_Sequence");
    super.new(name);
  endfunction

  virtual task body();
    repeat (num_transactions) begin
      `uvm_create(req)
      req.AWADDR.rand_mode(1);
      req.WDATA.rand_mode(1);
      req.AWID.rand_mode(1);
      req.WSTRB.rand_mode(1);
      // AWLEN must be 0 — driver handles only single-beat for random stress
      `uvm_rand_send_with(req, {
        req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
        req.WSTRB == 4'hF;
      })
      $display("STRESS_SEQ: Random transaction sent AWADDR=0x%0h WDATA=0x%0h",
               req.AWADDR, req.WDATA);
    end
  endtask

endclass


// ============================================================
// TP6: Fixed Burst Test
// ============================================================
class axi_tp6_fixed_burst_Sequence #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_tp6_fixed_burst_Sequence#(WIDTH, SIZE))

  localparam int BURST_LEN = 4;
  localparam int BASE_ADDR = 32'h00000060;

  logic [WIDTH-1:0] beat_data [BURST_LEN];

  function new(string name = "axi_tp6_fixed_burst_Sequence");
    super.new(name);
    beat_data[0] = 32'hA0A0A0A0;
    beat_data[1] = 32'hB1B1B1B1;
    beat_data[2] = 32'hC2C2C2C2;
    beat_data[3] = 32'hD3D3D3D3;  // last write — survives in RAM
  endfunction

  virtual task body();
    // --- Write phase: 4 items, one per beat ---
    for (int i = 0; i < BURST_LEN; i++) begin
      `uvm_create(req)
      `uvm_rand_send_with(req, {
        req.RW      == 1'b0;
        req.AWBURST == 2'b00;           // FIXED
        req.AWLEN   == (BURST_LEN - 1); // 3 => 4 beats
        req.AWSIZE  == 3'h2;            // 4-byte
        req.AWADDR  == BASE_ADDR;
        req.WDATA   == beat_data[i];
        req.WSTRB   == 4'hF;
      })
      $display("FIXED_BURST_SEQ: Write beat[%0d] WDATA=0x%0h AWADDR=0x%0h AWBURST=FIXED",
               i, beat_data[i], BASE_ADDR);
    end

    // --- Read phase: 4 items, one per beat ---
    for (int i = 0; i < BURST_LEN; i++) begin
      `uvm_create(req)
      `uvm_rand_send_with(req, {
        req.RW      == 1'b1;
        req.ARBURST == 2'b00;           // FIXED
        req.ARLEN   == (BURST_LEN - 1);
        req.ARSIZE  == 3'h2;
        req.ARADDR  == BASE_ADDR;
        req.AWLEN   == (BURST_LEN - 1); // tells driver this is burst read
        req.AWADDR  == BASE_ADDR;
        req.AWBURST == 2'b00;
      })
      $display("FIXED_BURST_SEQ: Read beat[%0d] ARADDR=0x%0h ARBURST=FIXED",
               i, BASE_ADDR);
    end
  endtask

endclass


    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_sequence#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_object_param_utils(axi_m_wr_Sequence#(WIDTH, SIZE))

  axi_tp2_reset_Sequence    #(WIDTH, SIZE) seq_tp2;
  axi_tp3_wstrb_Sequence    #(WIDTH, SIZE) seq_tp3;
  axi_tp4_handshake_Sequence#(WIDTH, SIZE) seq_tp4;
  axi_tp5_stress_Sequence   #(WIDTH, SIZE) seq_tp5;

  function new(string name = "axi_m_wr_Sequence");
    super.new(name);
    $display("m wr seq");
  endfunction

  virtual task body();
    // ---- TP1: single random write + readback ----
    $display("\n========== TP1: Write + Readback ==========");
    `uvm_create(req)
    $display("seq_item class defn");
    req.print();
    $display("m wr seq created with awvalid =%d, awaddr = %d", req.AWVALID, req.AWADDR);
    // Force single-beat so the driver's single-beat path is taken
    `uvm_rand_send_with(req, {
      req.RW == 0; req.AWLEN == 0; req.AWBURST == 2'b01;
      req.WSTRB == 4'hF;
    })
    $display("m wr seq sent");

    // ---- TP2 ----
    $display("\n========== TP2: Reset Verification ==========");
    seq_tp2 = axi_tp2_reset_Sequence#(WIDTH,SIZE)::type_id::create("tp2_wr");
    seq_tp2.start(get_sequencer());

    // ---- TP3 ----
    $display("\n========== TP3: Write Strobe Validation ==========");
    seq_tp3 = axi_tp3_wstrb_Sequence#(WIDTH,SIZE)::type_id::create("tp3_wr");
    seq_tp3.start(get_sequencer());

    // ---- TP4 ----
    $display("\n========== TP4: AXI Handshake Check ==========");
    seq_tp4 = axi_tp4_handshake_Sequence#(WIDTH,SIZE)::type_id::create("tp4_wr");
    seq_tp4.start(get_sequencer());

    // ---- TP5 ----
    $display("\n========== TP5: Random Stress Testing ==========");
    seq_tp5 = axi_tp5_stress_Sequence#(WIDTH,SIZE)::type_id::create("tp5_wr");
    seq_tp5.start(get_sequencer());
  endtask

endclass

`endif