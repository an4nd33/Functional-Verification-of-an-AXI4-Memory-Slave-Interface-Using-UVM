`timescale 1ns / 1ps

module top;

  bit clk, reset;
  always #5 clk = ~clk;

  
  axi_intf #(32, 3) intf (
      .clk   (clk),
      .reset (reset)
  );

    axi_ram #(
      .DATA_WIDTH     (32),
      .ADDR_WIDTH     (32),
      .STRB_WIDTH     (4),
      .ID_WIDTH       (4),
      .PIPELINE_OUTPUT(0)
  ) dut_inst (
      .clk            (intf.clk),
      .rst            (reset),

      // Write address channel
      .s_axi_awid     (intf.AWID),
      .s_axi_awaddr   (intf.AWADDR),
      .s_axi_awlen    (intf.AWLEN),
      .s_axi_awsize   (intf.AWSIZE),
      .s_axi_awburst  (intf.AWBURST),
            .s_axi_awlock   (intf.AWLOCK),
      .s_axi_awcache  (intf.AWCACHE),
      .s_axi_awprot   (intf.AWPROT),
      .s_axi_awvalid  (intf.AWVALID),
      .s_axi_awready  (intf.AWREADY),

      // Write data channel
      .s_axi_wdata    (intf.WDATA),
      .s_axi_wstrb    (intf.WSTRB),
      .s_axi_wlast    (intf.WLAST),
      .s_axi_wvalid   (intf.WVALID),
      .s_axi_wready   (intf.WREADY),

      // Write response channel
      .s_axi_bid      (intf.BID),
      .s_axi_bresp    (intf.BRESP),
      .s_axi_bvalid   (intf.BVALID),
      .s_axi_bready   (intf.BREADY),

      // Read address channel
      .s_axi_arid     (intf.ARID),
      .s_axi_araddr   (intf.ARADDR),
      .s_axi_arlen    (intf.ARLEN),
      .s_axi_arsize   (intf.ARSIZE),
      .s_axi_arburst  (intf.ARBURST),
      .s_axi_arlock   (intf.ARLOCK),
      .s_axi_arcache  (intf.ARCACHE),
      .s_axi_arprot   (intf.ARPROT),
      .s_axi_arvalid  (intf.ARVALID),
      .s_axi_arready  (intf.ARREADY),

      // Read data channel
      .s_axi_rid      (intf.RID),
      .s_axi_rdata    (intf.RDATA),
      .s_axi_rresp    (intf.RRESP),
      .s_axi_rlast    (intf.RLAST),
      .s_axi_rvalid   (intf.RVALID),
      .s_axi_rready   (intf.RREADY)
  );

  initial begin
    clk   = 0;
    reset = 1;
    intf.AWLOCK  = 1'b0;
    intf.AWCACHE = 4'b0;
    intf.AWPROT  = 3'b0;
    intf.ARLOCK  = 1'b0;
    intf.ARCACHE = 4'b0;
    intf.ARPROT  = 3'b0;
    #20 reset = 0;
  end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
    $display("HR:: In Top Registering Interface");
    uvm_config_db #(virtual axi_intf #(32, 3))::set(uvm_root::get(), "*", "intf", intf);
    $display("HR:: In top Running test");
    run_test("axi_Test");
  end

endmodule
