`timescale 1ns / 1ps

`ifndef MASTER_MONITOR
`define MASTER_MONITOR

import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_m_monitor #(int WIDTH = 32, int SIZE = 3) extends uvm_monitor;

  `uvm_component_param_utils(axi_m_monitor#(WIDTH, SIZE))

  virtual axi_intf #(WIDTH, SIZE) intf;
  uvm_analysis_port #(axi_m_Sequence_Item#(WIDTH, SIZE)) mon2sb_port;
  axi_m_Sequence_Item #(WIDTH, SIZE) w_tx;

  // Per-transaction capture flags
  bit aw_captured, w_captured, ar_captured, r_captured;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    w_tx = axi_m_Sequence_Item#(WIDTH,SIZE)::type_id::create("w_tx");
    mon2sb_port = new("mon2sb_port", this);
    if (!uvm_config_db#(virtual axi_intf#(WIDTH,SIZE))::get(this,"","intf",intf))
      `uvm_fatal("NO_VIF","virtual interface not found");
  endfunction

  virtual task run_phase(uvm_phase phase);
    @(negedge intf.reset);
    forever begin
      collect_trans();
      mon2sb_port.write(w_tx);
      // Reset flags for next transaction
      aw_captured = 0;
      w_captured  = 0;
      ar_captured = 0;
      r_captured  = 0;
    end
  endtask

  task collect_trans();
        forever begin
      @(posedge intf.clk);

      // ---- Write Address channel (captured once per transaction) ----
      if (intf.AWVALID && intf.AWREADY && !aw_captured) begin
        w_tx.AWADDR  = intf.AWADDR;
        w_tx.AWLEN   = intf.AWLEN;
        w_tx.AWSIZE  = intf.AWSIZE;
        w_tx.AWBURST = intf.AWBURST;
        aw_captured  = 1;
        $display("MON: Captured AWADDR=0x%0h AWLEN=%0d AWBURST=%0b",
                 w_tx.AWADDR, w_tx.AWLEN, w_tx.AWBURST);
      end

      // ---- Write Data channel (update every beat; done on WLAST) ----
      if (intf.WVALID && intf.WREADY) begin
        // Always overwrite   for FIXED burst the last beat is what matters
        w_tx.WDATA = intf.WDATA;
        w_tx.WSTRB = intf.WSTRB;
        w_tx.WLAST = intf.WLAST;
        $display("MON: Captured WDATA=0x%0h WLAST=%0b", w_tx.WDATA, intf.WLAST);
        if (intf.WLAST) begin
          w_captured = 1;
          $display("MON: WLAST seen   final WDATA=0x%0h", w_tx.WDATA);
        end
      end

      // ---- Read Address channel (captured once per transaction) ----
      if (intf.ARVALID && intf.ARREADY && !ar_captured) begin
        w_tx.ARADDR  = intf.ARADDR;
        w_tx.ARID    = intf.ARID;
        w_tx.ARLEN   = intf.ARLEN;
        w_tx.ARSIZE  = intf.ARSIZE;
        w_tx.ARBURST = intf.ARBURST;
        ar_captured  = 1;
        $display("MON: Captured ARADDR=0x%0h ARLEN=%0d ARBURST=%0b",
                 w_tx.ARADDR, w_tx.ARLEN, w_tx.ARBURST);
      end

      // ---- Read Data channel (update every beat; done on RLAST) ----
      if (intf.RVALID && intf.RREADY) begin
        w_tx.RID   = intf.RID;
        w_tx.RDATA = intf.RDATA;
        w_tx.RRESP = intf.RRESP;
        w_tx.RLAST = intf.RLAST;
        $display("MON: Captured RDATA=0x%0h RLAST=%0b", w_tx.RDATA, intf.RLAST);
        if (intf.RLAST) begin
          r_captured = 1;
          $display("MON: RLAST seen   final RDATA=0x%0h", w_tx.RDATA);
        end
      end

      // ---- All four channels done   report and exit ----
      if (aw_captured && w_captured && ar_captured && r_captured) begin
        $display("MON: All channels captured");
        w_tx.print();
        break;
      end
    end
  endtask

endclass

`endif