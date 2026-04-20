# ============================================================
#  run.do — Questa 10.6_1
#  AXI VIP Master — Full Test Plan + Functional Coverage
# ============================================================

# ---- 1. Clean and recreate work library --------------------
if [file exists work] { vdel -all }
vlib work
vmap work work

# ---- 2. Compile --------------------------------------------
#  +cover=bcst  : branch / condition / statement / toggle
vlog -sv \
  +incdir+/home/MGC/2021/AMS/questasim/v10.6_1/verilog_src/uvm-1.1d/src \
  +cover=bcst \
  ../tb/questa_compat/top/tb_top.sv

# ---- 3. Optimize -------------------------------------------
vopt work.top -o top_opt +acc

# ---- 4. Simulate -------------------------------------------
#  -coverage        : collect coverage data at runtime
#  -cvgperinstance  : track each covergroup instance separately
vsim work.top_opt \
  +UVM_TESTNAME=axi_Test \
  +UVM_VERBOSITY=UVM_LOW \
  -coverage \
  -cvgperinstance \
  -do "
    add wave :top:clk;
    add wave :top:reset;
    add wave :top:intf:AWVALID;
    add wave :top:intf:AWREADY;
    add wave :top:intf:AWADDR;
    add wave :top:intf:AWID;
    add wave :top:intf:AWLEN;
    add wave :top:intf:AWSIZE;
    add wave :top:intf:AWBURST;
    add wave :top:intf:WVALID;
    add wave :top:intf:WREADY;
    add wave :top:intf:WDATA;
    add wave :top:intf:WSTRB;
    add wave :top:intf:WLAST;
    add wave :top:intf:BVALID;
    add wave :top:intf:BREADY;
    add wave :top:intf:BRESP;
    add wave :top:intf:BID;
    add wave :top:intf:ARVALID;
    add wave :top:intf:ARREADY;
    add wave :top:intf:ARADDR;
    add wave :top:intf:ARID;
    add wave :top:intf:ARLEN;
    add wave :top:intf:ARSIZE;
    add wave :top:intf:ARBURST;
    add wave :top:intf:RVALID;
    add wave :top:intf:RREADY;
    add wave :top:intf:RDATA;
    add wave :top:intf:RLAST;
    add wave :top:intf:RRESP;
    add wave :top:intf:RID;

    run -all;
    wave zoom full;

    coverage save -onexit axi_coverage.ucdb;

    coverage report -detail \
      -cvg \
      -directive \
      -comments \
      -output coverage_report.txt;

   