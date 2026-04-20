`timescale 1ns / 1ps

`ifndef DRIVER
`define DRIVER

import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_m_driver #(int WIDTH = 32, int SIZE = 3)
    extends uvm_driver#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_component_param_utils(axi_m_driver#(WIDTH, SIZE))

  virtual axi_intf #(WIDTH, SIZE) intf;
  uvm_analysis_port #(axi_m_Sequence_Item#(WIDTH,SIZE)) drv2sb_port;

    logic [WIDTH-1:0]     burst_wdata_q[$]; // one entry per write beat
  logic [WIDTH-1:0]     burst_awaddr;
  logic [7:0]           burst_awlen;
  logic [SIZE-1:0]      burst_awsize;
  logic [SIZE-2:0]      burst_awburst;
  logic [(WIDTH/8)-1:0] burst_wstrb;
  logic [(WIDTH/8)-1:0] burst_awid;
  int                   burst_num_beats;
  int                   beat_idx;

  function new(string name = "axi_m_driver", uvm_component parent);
    super.new(name, parent);
    $display("inside m driver construct");
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv2sb_port = new("drv2sb_port", this);
    $display("inside m driver build phase");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual axi_intf#(WIDTH,SIZE))::get(this,"","intf",intf))
      `uvm_error("NOVIF",{"virtual interface must be set for: ",get_full_name(),".intf"})
    $display("inside master driver connect phase");
  endfunction

 
    intf.AWVALID <= 0; intf.WVALID  <= 0;
    intf.ARVALID <= 0; intf.BREADY  <= 0;
    intf.RREADY  <= 0; intf.WLAST   <= 0;

    @(negedge intf.reset);
    $display("DRV: Reset deasserted, starting");

    forever begin
      seq_item_port.get_next_item(req);
      @(posedge intf.clk);

      if (req.AWLEN == 0) begin
        req.RDATA   = req.WDATA;
        req.ARADDR  = req.AWADDR;
        req.ARLEN   = req.AWLEN;
        req.ARSIZE  = req.AWSIZE;
        req.ARBURST = req.AWBURST;

        drv2sb_port.write(req);
        seq_item_port.item_done();

        $display("DRV: Driving AWADDR=0x%0h WDATA=0x%0h WSTRB=0x%0h",
                  req.AWADDR, req.WDATA, req.WSTRB);

        do_write_addr_single();
        do_write_data_single();
        do_write_resp();
        do_read_addr_single();
        do_read_data_single();

        $display("DRV: Transaction done");

      end else begin
        
        // -- Step 1: latch from first item --
        burst_awaddr  = req.AWADDR;
        burst_awlen   = req.AWLEN;
        burst_awsize  = req.AWSIZE;
        burst_awburst = req.AWBURST;
        burst_wstrb   = req.WSTRB;
        burst_awid    = req.AWID;
        burst_num_beats = int'(req.AWLEN) + 1;

        burst_wdata_q.delete();
        burst_wdata_q.push_back(req.WDATA);
        seq_item_port.item_done();

                for (beat_idx = 1; beat_idx < burst_num_beats; beat_idx++) begin
          seq_item_port.get_next_item(req);
          burst_wdata_q.push_back(req.WDATA);
          seq_item_port.item_done();
        end

                for (beat_idx = 0; beat_idx < burst_num_beats; beat_idx++) begin
          seq_item_port.get_next_item(req);
          seq_item_port.item_done();
        end

        req.AWADDR  = burst_awaddr;
        req.AWLEN   = burst_awlen;
        req.AWSIZE  = burst_awsize;
        req.AWBURST = burst_awburst;
        req.WSTRB   = burst_wstrb;
        req.WDATA   = burst_wdata_q[burst_wdata_q.size()-1];
        req.RDATA   = req.WDATA;
        req.ARADDR  = burst_awaddr;
        req.ARLEN   = burst_awlen;
        req.ARSIZE  = burst_awsize;
        req.ARBURST = burst_awburst;

        drv2sb_port.write(req);

        $display("DRV: BURST AWADDR=0x%0h AWLEN=%0d AWBURST=%0b   %0d beats",
                  burst_awaddr, burst_awlen, burst_awburst, burst_num_beats);

        do_write_addr_burst();
        do_write_data_burst();
        do_write_resp();
        do_read_addr_burst();
        do_read_data_burst();

        $display("DRV: Burst transaction done");
      end
    end
  endtask
  task do_write_addr_single();
    @(posedge intf.clk);
    intf.AWVALID <= 1;
    intf.AWADDR  <= req.AWADDR;
    intf.AWID    <= req.AWID;
    intf.AWLEN   <= 0;
    intf.AWSIZE  <= req.AWSIZE;
    intf.AWBURST <= req.AWBURST;
    while (!intf.AWREADY) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.AWVALID <= 0;
    $display("DRV: Write address done");
  endtask

  task do_write_data_single();
    intf.WVALID <= 1;
    intf.WDATA  <= req.WDATA;
    intf.WSTRB  <= req.WSTRB;
    intf.WLAST  <= 1;
    while (!intf.WREADY) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.WVALID <= 0;
    intf.WLAST  <= 0;
    $display("DRV: Write data done");
  endtask

  task do_read_addr_single();
    intf.ARVALID <= 1;
    intf.ARADDR  <= req.AWADDR;
    intf.ARID    <= req.AWID;
    intf.ARLEN   <= 0;
    intf.ARSIZE  <= req.AWSIZE;
    intf.ARBURST <= req.AWBURST;
    intf.RREADY  <= 1;
    while (!intf.ARREADY) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.ARVALID <= 0;
    $display("DRV: Read address done");
  endtask

  task do_read_data_single();
    while (!intf.RVALID) @(posedge intf.clk);
    req.RDATA = intf.RDATA;
    $display("DRV: Read data = 0x%0h", intf.RDATA);
    @(posedge intf.clk);
    intf.RREADY <= 0;
  endtask

  
  // Drive AW channel once with burst parameters
  task do_write_addr_burst();
    @(posedge intf.clk);
    intf.AWVALID <= 1;
    intf.AWADDR  <= burst_awaddr;
    intf.AWID    <= burst_awid;
    intf.AWLEN   <= burst_awlen;
    intf.AWSIZE  <= burst_awsize;
    intf.AWBURST <= burst_awburst;
    while (!intf.AWREADY) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.AWVALID <= 0;
    $display("DRV: Write address done (burst AWLEN=%0d AWBURST=%0b)",
             burst_awlen, burst_awburst);
  endtask

  // Drive W channel: one beat per entry in burst_wdata_q, WLAST on last
  task do_write_data_burst();
    intf.WVALID <= 1;
    for (beat_idx = 0; beat_idx < burst_num_beats; beat_idx++) begin
      intf.WDATA <= burst_wdata_q[beat_idx];
      intf.WSTRB <= burst_wstrb;
      intf.WLAST <= (beat_idx == burst_num_beats - 1) ? 1'b1 : 1'b0;
      @(posedge intf.clk);
      while (!intf.WREADY) @(posedge intf.clk);
      $display("DRV: Write beat[%0d] WDATA=0x%0h WLAST=%0b",
               beat_idx, burst_wdata_q[beat_idx],
               (beat_idx == burst_num_beats - 1));
    end
    @(posedge intf.clk);
    intf.WVALID <= 0;
    intf.WLAST  <= 0;
    $display("DRV: Write data done (%0d beats)", burst_num_beats);
  endtask

   task do_read_addr_burst();
    intf.ARVALID <= 1;
    intf.ARADDR  <= burst_awaddr;
    intf.ARID    <= burst_awid;
    intf.ARLEN   <= burst_awlen;
    intf.ARSIZE  <= burst_awsize;
    intf.ARBURST <= burst_awburst;
    intf.RREADY  <= 1;
    while (!intf.ARREADY) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.ARVALID <= 0;
    $display("DRV: Read address done (burst ARLEN=%0d ARBURST=%0b)",
             burst_awlen, burst_awburst);
  endtask

  // Receive all R beats; keep last RDATA in req for scoreboard reference
  task do_read_data_burst();
    for (beat_idx = 0; beat_idx < burst_num_beats; beat_idx++) begin
      while (!intf.RVALID) @(posedge intf.clk);
      req.RDATA = intf.RDATA;
      $display("DRV: Read beat[%0d] RDATA=0x%0h RLAST=%0b",
               beat_idx, intf.RDATA, intf.RLAST);
      @(posedge intf.clk);
    end
    intf.RREADY <= 0;
    $display("DRV: Read data done (%0d beats, last=0x%0h)",
             burst_num_beats, req.RDATA);
  endtask

  // Write response   shared by single and burst
  task do_write_resp();
    intf.BREADY <= 1;
    while (!intf.BVALID) @(posedge intf.clk);
    @(posedge intf.clk);
    intf.BREADY <= 0;
    $display("DRV: Write response done BRESP=%0b", intf.BRESP);
  endtask

endclass

`endif