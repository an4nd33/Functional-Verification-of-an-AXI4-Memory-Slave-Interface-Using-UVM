`ifndef SUBSCRIBER
`define SUBSCRIBER

import uvm_pkg::*;
`include "uvm_macros.svh"

class AXI_Subscriber #(int WIDTH = 32, int SIZE = 3)
    extends uvm_subscriber#(axi_m_Sequence_Item#(WIDTH, SIZE));

  `uvm_component_param_utils(AXI_Subscriber#(WIDTH, SIZE))

  axi_m_Sequence_Item #(WIDTH, SIZE) tx;
  bit [(WIDTH/8)-1:0] wstrb_sample;

  // ================================================================
  // CG1: Write Address Channel Coverage
  // ================================================================
  covergroup AXI_Write_Address_cg;

    // Write address range bins
    cp_AWADDR : coverpoint tx.AWADDR {
      bins addr_low    = {[0:255]};
      bins addr_mid    = {[256:511]};
      bins addr_high   = {[512:1023]};
    }

    // Write burst type
    cp_AWBURST : coverpoint tx.AWBURST {
      bins FIXED = {2'b00};
      bins INCR  = {2'b01};
      bins WRAP  = {2'b10};
      illegal_bins RSVD = {2'b11};
    }

    // Write burst length
    cp_AWLEN : coverpoint tx.AWLEN {
      bins single    = {0};
      bins burst_2_4 = {[1:3]};
      bins burst_5_8 = {[4:7]};
      bins burst_long= {[8:$]};
    }

    // Write size
    cp_AWSIZE : coverpoint tx.AWSIZE {
      bins byte1 = {3'b000};
      bins byte2 = {3'b001};
      bins byte4 = {3'b010};
    }

    // Cross: burst type vs burst length
    cx_burst_len : cross cp_AWBURST, cp_AWLEN;

    // Cross: address range vs burst type
    cx_addr_burst : cross cp_AWADDR, cp_AWBURST;

  endgroup

  // ================================================================
  // CG2: Write Data Channel Coverage
  // ================================================================
  covergroup AXI_Write_Data_cg;

    // Write data patterns
    cp_WDATA : coverpoint tx.WDATA {
      bins zero      = {32'h00000000};
      bins all_ones  = {32'hFFFFFFFF};
      bins walking_1 = {32'h55555555};
      bins walking_0 = {32'hAAAAAAAA};
      bins other     = default;
    }

    // Write strobe patterns
    cp_WSTRB : coverpoint tx.WSTRB {
      bins byte0_only  = {4'b0001};
      bins byte1_only  = {4'b0010};
      bins byte2_only  = {4'b0100};
      bins byte3_only  = {4'b1000};
      bins upper_half  = {4'b1100};
      bins lower_half  = {4'b0011};
      bins all_bytes   = {4'b1111};
      bins partial     = {[1:14]};
    }

    // WLAST seen
    cp_WLAST : coverpoint tx.WLAST {
      bins last     = {1'b1};
      bins not_last = {1'b0};
    }

  endgroup

  // ================================================================
  // CG3: Write Response Channel Coverage
  // ================================================================
  covergroup AXI_Write_Resp_cg;

    // BRESP values
    cp_BRESP : coverpoint tx.BRESP {
      bins OKAY   = {2'b00};
      bins EXOKAY = {2'b01};
      bins SLVERR = {2'b10};
      bins DECERR = {2'b11};
    }

  endgroup

  // ================================================================
  // CG4: Read Address Channel Coverage
  // ================================================================
  covergroup AXI_Read_Address_cg;

    // Read address range
    cp_ARADDR : coverpoint tx.ARADDR {
      bins addr_low    = {[0:255]};
      bins addr_mid    = {[256:511]};
      bins addr_high   = {[512:1023]};
    }

    // Read burst type
    cp_ARBURST : coverpoint tx.ARBURST {
      bins FIXED = {2'b00};
      bins INCR  = {2'b01};
      bins WRAP  = {2'b10};
      illegal_bins RSVD = {2'b11};
    }

    // Read burst length
    cp_ARLEN : coverpoint tx.ARLEN {
      bins single    = {0};
      bins burst_2_4 = {[1:3]};
      bins burst_5_8 = {[4:7]};
      bins burst_long= {[8:$]};
    }

    // Read size
    cp_ARSIZE : coverpoint tx.ARSIZE {
      bins byte1 = {3'b000};
      bins byte2 = {3'b001};
      bins byte4 = {3'b010};
    }

    // Cross: read burst type vs read burst length
    cx_rd_burst_len : cross cp_ARBURST, cp_ARLEN;

  endgroup

  // ================================================================
  // CG5: Read Data Channel Coverage
  // ================================================================
  covergroup AXI_Read_Data_cg;

    // Read data patterns
    cp_RDATA : coverpoint tx.RDATA {
      bins zero      = {32'h00000000};
      bins all_ones  = {32'hFFFFFFFF};
      bins other     = default;
    }

    // Read response
    cp_RRESP : coverpoint tx.RRESP {
      bins OKAY   = {2'b00};
      bins EXOKAY = {2'b01};
      bins SLVERR = {2'b10};
      bins DECERR = {2'b11};
    }

    // RLAST
    cp_RLAST : coverpoint tx.RLAST {
      bins last     = {1'b1};
      bins not_last = {1'b0};
    }

  endgroup

  // ================================================================
  // CG6: Transaction-level Coverage
  // ================================================================
  covergroup AXI_Transaction_cg;

    // Read vs Write
    cp_RW : coverpoint tx.RW {
      bins write = {1'b0};
      bins read  = {1'b1};
    }

    // Write address vs read address match (same-address write+read)
    cp_addr_match : coverpoint (tx.AWADDR == tx.ARADDR) {
      bins match    = {1'b1};
      bins no_match = {1'b0};
    }

    // Burst type for write
    cp_wr_burst : coverpoint tx.AWBURST {
      bins FIXED = {2'b00};
      bins INCR  = {2'b01};
      bins WRAP  = {2'b10};
    }

    // Cross: RW vs burst type
    cx_rw_burst : cross cp_RW, cp_wr_burst;

    // Cross: RW vs address range
    cp_addr_range : coverpoint tx.AWADDR {
      bins low  = {[0:255]};
      bins mid  = {[256:511]};
      bins high = {[512:1023]};
    }
    cx_rw_addr : cross cp_RW, cp_addr_range;

  endgroup

  // ================================================================
  // CG7: WSTRB per-byte coverage (sampled separately)
  // ================================================================
  covergroup AXI_WSTRB_cg;
    cp_WSTRB_byte : coverpoint wstrb_sample {
      bins strb_vals[16] = {[0:$]};
    }
  endgroup

  // ----------------------------------------------------------------
  // Constructor
  // ----------------------------------------------------------------
  function new(string name = "AXI_Subscriber", uvm_component parent);
    super.new(name, parent);
    AXI_Write_Address_cg = new();
    AXI_Write_Data_cg    = new();
    AXI_Write_Resp_cg    = new();
    AXI_Read_Address_cg  = new();
    AXI_Read_Data_cg     = new();
    AXI_Transaction_cg   = new();
    AXI_WSTRB_cg         = new();
  endfunction : new

  // ----------------------------------------------------------------
  // write()   called by monitor's analysis port on every transaction
  // ----------------------------------------------------------------
  virtual function void write(axi_m_Sequence_Item#(WIDTH, SIZE) t);
    tx = t;

    // Sample all covergroups
    AXI_Write_Address_cg.sample();
    AXI_Write_Data_cg.sample();
    AXI_Write_Resp_cg.sample();
    AXI_Read_Address_cg.sample();
    AXI_Read_Data_cg.sample();
    AXI_Transaction_cg.sample();

    // Sample WSTRB per-byte
    foreach (tx.WSTRB[i]) begin
      wstrb_sample = tx.WSTRB[i];
      AXI_WSTRB_cg.sample();
    end

    $display("COV: Transaction sampled RW=%0b AWADDR=0x%0h WDATA=0x%0h AWBURST=%0b AWLEN=%0d",
             tx.RW, tx.AWADDR, tx.WDATA, tx.AWBURST, tx.AWLEN);
  endfunction

   function void report_phase(uvm_phase phase);
    $display("=========================================");
    $display("  FUNCTIONAL COVERAGE REPORT");
    $display("=========================================");
    $display("  Write Address Coverage : %0.2f%%",
             AXI_Write_Address_cg.get_coverage());
    $display("  Write Data Coverage    : %0.2f%%",
             AXI_Write_Data_cg.get_coverage());
    $display("  Write Response Coverage: %0.2f%%",
             AXI_Write_Resp_cg.get_coverage());
    $display("  Read Address Coverage  : %0.2f%%",
             AXI_Read_Address_cg.get_coverage());
    $display("  Read Data Coverage     : %0.2f%%",
             AXI_Read_Data_cg.get_coverage());
    $display("  Transaction Coverage   : %0.2f%%",
             AXI_Transaction_cg.get_coverage());
    $display("  WSTRB Coverage         : %0.2f%%",
             AXI_WSTRB_cg.get_coverage());
    $display("-----------------------------------------");
    $display("  OVERALL COVERAGE       : %0.2f%%",
             $get_coverage());
    $display("=========================================");
  endfunction

endclass

`endif