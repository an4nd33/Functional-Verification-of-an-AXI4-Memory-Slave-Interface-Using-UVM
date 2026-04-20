`timescale 1ns / 1ps

`ifndef SCOREBOARDS
`define SCOREBOARDS

import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_scoreboard #(
    int WIDTH = 32,
    int SIZE  = 3
) extends uvm_scoreboard;

  `uvm_component_param_utils(axi_scoreboard#(WIDTH, SIZE))

  uvm_analysis_export #(axi_m_Sequence_Item #(WIDTH, SIZE)) drv2sb_export_drv;
  uvm_analysis_export #(axi_m_Sequence_Item #(WIDTH, SIZE)) mon2sb_export_mon;

  uvm_tlm_analysis_fifo #(axi_m_Sequence_Item #(WIDTH, SIZE)) expfifo;
  uvm_tlm_analysis_fifo #(axi_m_Sequence_Item #(WIDTH, SIZE)) actualfifo;

  virtual axi_intf #(WIDTH, SIZE) intf;

  axi_m_Sequence_Item #(WIDTH, SIZE) mon_tx, drv_tx;

  int pass_count = 0;
  int fail_count = 0;

  function new(string name = "axi_scoreboard", uvm_component parent);
    super.new(name, parent);
    $display("In Scoreboard Constructor");
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv2sb_export_drv = new("drv2sb_export_drv", this);
    mon2sb_export_mon = new("mon2sb_export_mon", this);
    expfifo    = new("expfifo",    this);
    actualfifo = new("actualfifo", this);
    mon_tx = axi_m_Sequence_Item#(WIDTH, SIZE)::type_id::create("mon_tx");
    drv_tx = axi_m_Sequence_Item#(WIDTH, SIZE)::type_id::create("drv_tx");
    $display("In Scoreboard build phase");
  endfunction

  function void connect_phase(uvm_phase phase);
    drv2sb_export_drv.connect(expfifo.analysis_export);
    mon2sb_export_mon.connect(actualfifo.analysis_export);
    $display("In Scoreboard Connect phase");
  endfunction

  virtual task run_phase(uvm_phase phase);
    forever begin
      expfifo.get(drv_tx);
      actualfifo.get(mon_tx);
      compare();
    end
  endtask

  virtual function void compare();
    logic [WIDTH-1:0] masked_expected, masked_actual;
    bit   strobe_check_valid;
    string burst_str;

       case (drv_tx.AWBURST)
      2'b00:   burst_str = "FIXED";
      2'b01:   burst_str = "INCR";
      2'b10:   burst_str = "WRAP";
      default: burst_str = "UNDEF";
    endcase

    $display("SB: Checking WDATA=0x%0h vs RDATA=0x%0h | AWADDR=0x%0h vs ARADDR=0x%0h | BURST=%s AWLEN=%0d",
             drv_tx.WDATA, mon_tx.RDATA,
             drv_tx.AWADDR, mon_tx.AWADDR,
             burst_str, drv_tx.AWLEN);
    masked_expected = '0;
    masked_actual   = '0;
    strobe_check_valid = 0;
    for (int b = 0; b < WIDTH/8; b++) begin
      if (drv_tx.WSTRB[b]) begin
        masked_expected[b*8 +: 8] = drv_tx.WDATA[b*8 +: 8];
        masked_actual  [b*8 +: 8] = mon_tx.RDATA[b*8 +: 8];
        strobe_check_valid = 1;
      end
    end

    if (!strobe_check_valid) begin
      `uvm_warning("SB_DATA", "WSTRB=0 - no bytes enabled, skipping data check")
    end else if (masked_expected === masked_actual) begin
      `uvm_info("SB_DATA",
        $sformatf("DATA CHECK (%s AWLEN=%0d WSTRB=0x%0h): PASSED - expected=0x%0h got=0x%0h",
                  burst_str, drv_tx.AWLEN, drv_tx.WSTRB,
                  masked_expected, masked_actual), UVM_LOW)
      $display("------ INFO : TEST CASE DATA PASSED ------");
      pass_count++;
    end else begin
      `uvm_error("SB_DATA",
        $sformatf("DATA CHECK (%s AWLEN=%0d WSTRB=0x%0h): FAILED - expected=0x%0h got=0x%0h",
                  burst_str, drv_tx.AWLEN, drv_tx.WSTRB,
                  masked_expected, masked_actual))
      $display("------ ERROR : TEST CASE DATA FAILED ------");
      fail_count++;
    end

    // ------------------------------------------------------------------
    // ADDRESS CHECK
    // ------------------------------------------------------------------
    if (mon_tx.AWADDR === drv_tx.AWADDR) begin
      `uvm_info("SB_ADDR",
        $sformatf("ADDR CHECK (%s): PASSED", burst_str), UVM_LOW)
      $display("------ INFO : TEST CASE ADDRESS PASSED ------");
      pass_count++;
    end else begin
      `uvm_error("SB_ADDR",
        $sformatf("ADDR CHECK (%s): FAILED - Expected 0x%0h Got 0x%0h",
                  burst_str, drv_tx.AWADDR, mon_tx.AWADDR))
      $display("------ ERROR : TEST CASE ADDRESS FAILED ------");
      fail_count++;
    end

        if (drv_tx.AWLEN > 0) begin
      if (mon_tx.AWBURST === drv_tx.AWBURST) begin
        `uvm_info("SB_BURST",
          $sformatf("BURST CHECK: PASSED - type=%s AWLEN=%0d",
                    burst_str, drv_tx.AWLEN), UVM_LOW)
        $display("------ INFO : BURST TYPE CHECK PASSED ------");
        pass_count++;
      end else begin
        `uvm_error("SB_BURST",
          $sformatf("BURST CHECK: FAILED - expected AWBURST=0x%0h got=0x%0h",
                    drv_tx.AWBURST, mon_tx.AWBURST))
        $display("------ ERROR : BURST TYPE CHECK FAILED ------");
        fail_count++;
      end
    end

  endfunction

  function void report_phase(uvm_phase phase);
    $display("=========================================");
    $display("  SCOREBOARD SUMMARY");
    $display("  Total PASS checks : %0d", pass_count);
    $display("  Total FAIL checks : %0d", fail_count);
    $display("=========================================");
  endfunction

endclass

`endif