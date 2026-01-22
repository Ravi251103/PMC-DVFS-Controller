#!/bin/bash

################################################################################
# PMC DVFS Design - Quick Start Script
#
# One-command compilation, simulation, and waveform viewing!
#
# Usage:
#   ./quick_start.sh
#
# This script:
#   1. Compiles all RTL modules
#   2. Runs simulation and generates waveforms
#   3. Opens waveform viewer automatically
#
################################################################################

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════╗"
echo "║  PMC DVFS Design - Quick Start (Compile → Run → View)   ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Change to sim directory if needed
if [ ! -f "pmc_testbench_modular.v" ]; then
    if [ -f "sim/pmc_testbench_modular.v" ]; then
        cd sim
        echo "✓ Changed to sim directory"
    else
        echo -e "${RED}✗ Error: Cannot find pmc_testbench_modular.v${NC}"
        echo "  Make sure you're in the correct directory"
        exit 1
    fi
fi

echo ""
echo -e "${BLUE}Step 1: Compiling RTL modules and testbench...${NC}"
if [ -f "compile_iverilog.sh" ]; then
    ./compile_iverilog.sh
else
    echo -e "${RED}✗ compile_iverilog.sh not found${NC}"
    echo "  Creating it now..."
    # Fallback to direct compilation
    iverilog -g1995 -o pmc_sim.vvp ../rtl/*.v pmc_testbench_modular.v
fi

echo ""
echo -e "${BLUE}Step 2: Running simulation and generating waveforms...${NC}"
vvp pmc_sim.vvp -v pmc_sim.vcd

echo ""
echo -e "${BLUE}Step 3: Opening waveform viewer...${NC}"
if command -v gtkwave &> /dev/null; then
    gtkwave pmc_sim.vcd &
    sleep 2
    echo -e "${GREEN}✓ GTKWave opened${NC}"
else
    echo -e "${RED}✗ GTKWave not found${NC}"
    echo "  Install: sudo apt-get install gtkwave"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}  Complete! All steps done successfully. ✓         ${GREEN}║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}What to do next in GTKWave:${NC}"
echo "  1. Look at left panel (Hierarchy)"
echo "  2. Expand 'testbench' by clicking [+]"
echo "  3. Double-click on signals to add them to waveform:"
echo "     • workload_percent"
echo "     • curr_state"
echo "     • voltage_cmd"
echo "     • freq_cmd"
echo "  4. Use scroll wheel to zoom, 'z' to fit all"
echo ""
