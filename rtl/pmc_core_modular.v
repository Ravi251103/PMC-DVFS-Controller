//=============================================================
// Module: pmc_core_modular
// Description:
//   Top-level Power Management Controller (PMC).
//   Integrates workload calculation, FSM-based DVFS control,
//   and voltage/frequency command generation.
//=============================================================


////////////////////////////////////////////////////////////////////////////////
// File: pmc_core.v
// Description: Power Management Controller - Top Level (Modular Version)
// Purpose: Integrates all PMC submodules into unified system
// Hierarchy:
//   pmc_core (top)
//     ├── instr_counter
//     ├── workload_calculator
//     ├── fsm_dvfs
//     ├── vf_lookup
//     └── register_file
////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ps

module pmc_core (
    // Clock and Reset
    input           clk,
    input           rst_n,

    // Instruction Interface
    input           instr_pulse,
     input  sync_window, 

    // Configuration Interface
    input  [7:0]    config_addr,
    input  [31:0]   config_data_in,
    input           config_we,
    input           config_re,
    output [31:0]   config_data_out,

    // DVFS Command Outputs
    output [3:0]    voltage_cmd,
    output [3:0]    freq_cmd,
    output [2:0]    current_state,
    output [10:0]   workload_metric
);

    // Internal signal interconnects
    wire [31:0]     instr_count;
    wire [31:0]     window_counter;
    wire            window_expired;
    wire [10:0]     workload_percent;
    wire [2:0]      curr_state;
    wire [2:0]      next_state;
    wire [10:0]     threshold_1;
    wire [10:0]     threshold_2;
    wire [10:0]     threshold_3;
    wire [10:0]     threshold_4;
    wire [10:0]     hysteresis;

    //========================================================================
    // MODULE INSTANTIATIONS
    //========================================================================

    // 1. Instruction Counter Module
    instr_counter instr_counter_inst (
        .clk                (clk),
        .rst_n              (rst_n),
        .instr_pulse        (instr_pulse),
        .instr_count        (instr_count),
        .sync_window        (sync_window),
        .window_counter     (window_counter),
        .window_expired     (window_expired)
    );

    // 2. Workload Calculator Module
    workload_calculator workload_calc_inst (
        .clk                (clk),
        .rst_n              (rst_n),
        .instr_count        (instr_count),
        .window_expired     (window_expired),
        .workload_percent   (workload_percent)
    );

    // 3. DVFS FSM Module
    fsm_dvfs fsm_inst (
        .clk                (clk),
        .rst_n              (rst_n),
        .workload_percent   (workload_percent),
        .threshold_1        (threshold_1),
        .threshold_2        (threshold_2),
        .threshold_3        (threshold_3),
        .threshold_4        (threshold_4),
        .hysteresis         (hysteresis),
        .window_expired     (window_expired),
        .curr_state         (curr_state),
        .next_state         (next_state)
    );

    // 4. V-F Lookup Table Module
    vf_lookup vf_lookup_inst (
        .state              (curr_state),
        .voltage_cmd        (voltage_cmd),
        .freq_cmd           (freq_cmd)
    );

    // 5. Register File Module
    register_file reg_file_inst (
        .clk                (clk),
        .rst_n              (rst_n),
        .config_addr        (config_addr),
        .config_data_in     (config_data_in),
        .config_we          (config_we),
        .config_re          (config_re),
        .config_data_out    (config_data_out),
        .curr_state         (curr_state),
        .workload_percent   (workload_percent),
        .instr_count        (instr_count),
        .window_counter     (window_counter),
        .voltage_cmd        (voltage_cmd),
        .freq_cmd           (freq_cmd),
        .threshold_1        (threshold_1),
        .threshold_2        (threshold_2),
        .threshold_3        (threshold_3),
        .threshold_4        (threshold_4),
        .hysteresis         (hysteresis)
    );

    //========================================================================
    // Top-Level Output Assignments
    //========================================================================
    assign current_state = curr_state;
    assign workload_metric = workload_percent;

endmodule  // pmc_core

////////////////////////////////////////////////////////////////////////////////
// End of File: pmc_core.v
////////////////////////////////////////////////////////////////////////////////
