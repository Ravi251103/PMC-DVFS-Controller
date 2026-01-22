//=============================================================
// Module: register_file
// Description:
//   Simple register storage for DVFS configuration and state.
//=============================================================


////////////////////////////////////////////////////////////////////////////////
// File: register_file.v
// Description: Configuration Register File
// Purpose: Memory-mapped I/O for control and monitoring
////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ps

// REGISTER STORAGE ROLE:
 // - Holds DVFS state and configuration values
 // - Mimics control/status registers in real SoCs
 // - Keeps PMC extensible for software control later

module register_file (
    input           clk,
    input           rst_n,

    input [7:0]     config_addr,
    input [31:0]    config_data_in,
    input           config_we,
    input           config_re,
    output reg [31:0]   config_data_out,

    // Status inputs from other modules
    input [2:0]     curr_state,
    input [10:0]    workload_percent,
    input [31:0]    instr_count,
    input [31:0]    window_counter,
    input [3:0]     voltage_cmd,
    input [3:0]     freq_cmd,

    // Configuration outputs to FSM
    output reg [10:0]   threshold_1,
    output reg [10:0]   threshold_2,
    output reg [10:0]   threshold_3,
    output reg [10:0]   threshold_4,
    output reg [10:0]   hysteresis
);

    //========================================================================
    // Register Write Logic
    //========================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            threshold_1 <= 11'd30;   // 30%
            threshold_2 <= 11'd60;   // 60%
            threshold_3 <= 11'd80;   // 80%
            threshold_4 <= 11'd90;   // 90%
            hysteresis  <= 11'd5;    // 5%
        end else if (config_we) begin
            case (config_addr)
                8'h01: threshold_1 <= config_data_in[10:0];
                8'h02: threshold_2 <= config_data_in[10:0];
                8'h03: threshold_3 <= config_data_in[10:0];
                8'h04: threshold_4 <= config_data_in[10:0];
                8'h05: hysteresis  <= config_data_in[10:0];
                default: begin end
            endcase
        end
    end

    //========================================================================
    // Register Read Logic
    //========================================================================
    always @(*) begin
        case (config_addr)
            8'h00: config_data_out = {13'h0, workload_percent, curr_state};
            8'h01: config_data_out = {21'h0, threshold_1};
            8'h02: config_data_out = {21'h0, threshold_2};
            8'h03: config_data_out = {21'h0, threshold_3};
            8'h04: config_data_out = {21'h0, threshold_4};
            8'h05: config_data_out = {21'h0, hysteresis};
            8'h06: config_data_out = instr_count;
            8'h07: config_data_out = window_counter;
            8'h08: config_data_out = {28'h0, voltage_cmd};
            8'h09: config_data_out = {28'h0, freq_cmd};
            default: config_data_out = 32'h0;
        endcase
    end

endmodule  // register_file

////////////////////////////////////////////////////////////////////////////////
// End of File: register_file.v
////////////////////////////////////////////////////////////////////////////////
