# PMC–DVFS Verilog Project  
**Power Management Controller with Dynamic Voltage and Frequency Scaling**

---

## Overview

This project implements a **Power Management Controller (PMC)** with **Dynamic Voltage and Frequency Scaling (DVFS)** using **Verilog HDL**.

The design:
- Monitors workload using instruction-level activity
- Computes workload percentage over a fixed measurement window
- Uses an FSM-based DVFS policy
- Generates digital voltage and frequency control commands
- Is verified using a **self-contained testbench** (no processor core required)

The project is simulated inside an **OpenLane ASIC environment** using RTL simulation tools.

---

## Project Structure

```
project/
├── rtl/
│   ├── pmc_core.v
│   ├── fsm_dvfs.v
│   ├── workload_calculator.v
│   ├── instr_counter.v
│   ├── vf_lookup.v
│   └── register_file.v
│
├── sim/
│   ├── pmc_testbench.v
│   ├── quick_start.sh
│   └── pmc_sim.vcd
```

---

## Tools Used

- **OpenLane** (Docker-based ASIC environment)
- **Icarus Verilog** (RTL simulation)
- **GTKWave** (waveform visualization)

> OpenLane is used as a **controlled ASIC toolchain environment**.  
> This project performs **RTL functional simulation only**.

---

## Running the Simulation using OpenLane

### Step 1: Start OpenLane Docker

```bash
make mount
```

---

### Step 2: Place Project inside OpenLane Designs Folder

```
openlane/designs/PMC_DVFS/project/
```

---

### Step 3: Navigate to Simulation Directory

```bash
cd /openlane/designs/PMC_DVFS/project/sim
```

---

### Step 4: Make Script Executable

```bash
chmod +x quick_start.sh
```

---

### Step 5: Run the Simulation

```bash
./quick_start.sh
```

---

## Viewing Waveforms

```bash
gtkwave pmc_sim.vcd
```

---

## Testbench Methodology

- Instruction pulses emulate retired instructions
- Fixed 1000-cycle measurement window
- Deterministic workload generation
- DVFS state transitions verified

---

## Scope Clarification

✔ RTL simulation  
✔ OpenLane environment  
✘ No synthesis or PnR  

---

## Author

**Divyesh, Nitin Yadav, Ravi Prakash**  
B.Tech Final Year Project  
