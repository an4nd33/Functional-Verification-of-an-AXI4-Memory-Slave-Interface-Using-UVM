# AXI VIP Master – README

## 📁 Project Structure

```
verification_course_project/
│
├── sim/
│   ├── work/                  # Simulation working library (auto-generated)
│   ├── run.do                 # Main simulation script (compile + run + waves)
│   ├── transcript             # Simulation log file
│   ├── modelsim.ini           # QuestaSim library mapping configuration
│   ├── dump.vcd               # Waveform dump file
│   └── coverage_report.txt   # Functional coverage report (auto-generated)
│
└── tb/
    └── questa_compat/
        │
        ├── rtl/
        │   └── axi_slave_dut.sv        # AXI4 RAM DUT (axi_ram module)
        │  
        ├── tb
        │   └── my_interface.sv         # AXI4 virtual interface definition
        │   ├── my_seq_item.sv          # AXI transaction class (sequence item)
        │   ├── my_sqncr.sv             # UVM sequencer
        │   ├── axi_m_seq.sv            # All sequences (TP1–TP6)
        │   ├── axi_m_drv.sv            # Master driver (single-beat + burst)
        │   ├── axi_m_mon.sv            # Monitor (samples AXI handshakes)
        │   ├── axi_m_agent.sv          # Master agent (seq + drv + mon)
        │   ├── axi_s_agent.sv          # Slave agent (passive)
        │   └── axi_s_drv.sv            # Slave driver (AWREADY response)   
        ├── agent/
        │   
        │
        ├── env/
        │   ├── axi_sb.sv               # Scoreboard (data + address + burst checks)
        │   ├── axi_subscriber.sv       # Functional coverage subscriber (7 covergroups)
        │   └── axi_env.sv              # Environment (agent + scoreboard + subscriber)
        │
        └── top/
            ├── my_seq_item.sv          # Sequence item (included via tb_top)
            ├── axi_test.sv             # Top-level test (runs TP1–TP6)
            ├── axi_top.sv              # DUT instantiation + clock/reset + config_db
            └── tb_top.sv              # Compilation top (include order + defines)
```

---

## 🔧 Tool & Environment

| Item | Details |
|---|---|
| **Tool** | Mentor QuestaSim 10.6_1 (Linux server) |
| **UVM** | UVM 1.1d (built-in with Questa) |
| **UVM Path** | `/home/MGC/2021/AMS/questasim/v10.6_1/verilog_src/uvm-1.1d/src` |
| **Server** | `mentorserver` (accessed via MobaXterm with X11 forwarding) |
| **DUT** | `axi_ram` — parameterised AXI4 SRAM (`DATA_WIDTH=32, ADDR_WIDTH=32`) |

---

## 📋 Test Plan Summary

| Test Plan | Sequence Class | Description |
|---|---|---|
| **TP1** | `axi_m_wr_Sequence` | Single random write + read-back (INCR burst, WSTRB=0xF) |
| **TP2** | `axi_tp2_reset_Sequence` | Write during reset assertion — verifies reset behaviour |
| **TP3** | `axi_tp3_wstrb_Sequence` | Partial write strobe patterns (0001, 0010, 1100, 1111) |
| **TP4** | `axi_tp4_handshake_Sequence` | AW/W/B channel handshake verification |
| **TP5** | `axi_tp5_stress_Sequence` | 5 random write transactions (stress/randomization test) |
| **TP6** | `axi_tp6_fixed_burst_Sequence` | 4-beat FIXED burst write + read-back at address 0x60 |

---

## 📊 Functional Coverage Groups

Implemented in `axi_subscriber.sv` — sampled on every monitor transaction:

| Covergroup | Signals Covered |
|---|---|
| `AXI_Write_Address_cg` | AWADDR range, AWBURST, AWLEN, AWSIZE + crosses |
| `AXI_Write_Data_cg` | WDATA patterns, WSTRB patterns, WLAST |
| `AXI_Write_Resp_cg` | BRESP (OKAY / EXOKAY / SLVERR / DECERR) |
| `AXI_Read_Address_cg` | ARADDR range, ARBURST, ARLEN, ARSIZE + crosses |
| `AXI_Read_Data_cg` | RDATA patterns, RRESP, RLAST |
| `AXI_Transaction_cg` | RW type, address match, RW×burst cross, RW×address cross |
| `AXI_WSTRB_cg` | Per-byte strobe value coverage |

---

## 🚀 How to Run Simulation

### 1. GUI Mode (QuestaSim with Waveforms)

Connect to the server with X11 forwarding (MobaXterm handles this automatically):

```bash
cd ~/sim
vsim -do run.do &
```

✔ This performs:
- Deletes and recreates the `work` library
- Compiles all files via `tb_top.sv` (single-file compilation)
- Runs `vopt +acc` for full signal visibility
- Opens QuestaSim GUI with waveform window
- Adds all 31 AXI interface signals to wave automatically
- Runs simulation for 10000ns
- Zooms wave to full view
- Prints functional coverage report to transcript and `coverage_report.txt`

✔ Verifies:
- AXI4 write address handshake (AWVALID/AWREADY)
- AXI4 write data handshake (WVALID/WREADY/WLAST)
- AXI4 write response (BVALID/BREADY/BRESP)
- AXI4 read address handshake (ARVALID/ARREADY)
- AXI4 read data return (RVALID/RREADY/RDATA/RLAST)
- Scoreboard data + address + burst type checks
- Functional coverage across all 7 covergroups

---

### 2. Command Line Mode (No GUI)

```bash
cd ~/sim

# Edit run.do: change 'vsim work.top_opt' to 'vsim -c work.top_opt'
# Then run:
vsim -c -do run.do
```

✔ This performs:
- Full compile, optimize, simulate in terminal
- Prints all UVM messages, scoreboard results, coverage report to transcript

---

### 3. Adding Waves Manually (if wave window is empty)

If the wave window opens blank, type in the QuestaSim transcript:

```tcl
add wave :top:clk
add wave :top:reset
add wave :top:intf:AWVALID
add wave :top:intf:AWREADY
add wave :top:intf:AWADDR
add wave :top:intf:WVALID
add wave :top:intf:WREADY
add wave :top:intf:WDATA
add wave :top:intf:WSTRB
add wave :top:intf:WLAST
add wave :top:intf:BVALID
add wave :top:intf:BREADY
add wave :top:intf:ARVALID
add wave :top:intf:ARREADY
add wave :top:intf:ARADDR
add wave :top:intf:RVALID
add wave :top:intf:RREADY
add wave :top:intf:RDATA
add wave :top:intf:RLAST
restart -f
run 10000ns
wave zoom full
```

---

### 4. View Coverage Report

After simulation, the coverage report is saved to:
```bash
cat ~/sim/coverage_report.txt
```

Or view it inside QuestaSim via **Tools → Coverage Report**.

---

### 5. Clean Simulation Files

```bash
cd ~/sim
rm -rf work/ transcript modelsim.ini dump.vcd coverage_report.txt vsim.wlf
```

---

## 📌 Key Signal Paths (QuestaSim)

| Signal | Questa Path |
|---|---|
| Clock | `:top:clk` |
| Reset | `:top:reset` |
| AXI Interface signals | `:top:intf:SIGNAL_NAME` |
| DUT internals | `:top:dut_inst:SIGNAL_NAME` |

> **Note:** Use the colon-separated format (`:top:intf:AWADDR`) — not slash format — for `add wave` commands in Questa 10.6_1.

---


## ⚠️ Known Limitations

- Only **single-beat** and **FIXED burst** transactions are supported (by DUT design)
- Scoreboard runs one comparison per transaction — no pipelining
- Slave agent (`axi_s_agent`) is passive — DUT handles all slave responses
- Address must be within lower 10-bit range (`AWADDR[31:10] == 0`) to fit RAM depth
