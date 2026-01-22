//=============================================================
// Module: vf_lookup
// Description:
//   Lookup table mapping DVFS state to voltage and frequency
//   command values (digital representation).
//=============================================================


////////////////////////////////////////////////////////////////////////////////
// File: vf_lookup.v
// Description: Voltage-Frequency Lookup Table
// Purpose: Maps DVFS state to voltage and frequency commands
////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ps

// VOLTAGE/FREQUENCY LOOKUP TABLE:
 // - Maps DVFS state to discrete V/F commands
 // - Digital representation matches PMIC control interfaces
 // - Table-based approach allows easy future scaling

module vf_lookup (
    input [2:0]     state,

    output reg [3:0]    voltage_cmd,
    output reg [3:0]    freq_cmd
);

    // State definitions
    parameter SLEEP  = 3'b000;
    parameter LOW    = 3'b001;
    parameter MEDIUM = 3'b010;
    parameter HIGH   = 3'b011;
    parameter FULL   = 3'b100;

    //========================================================================
    // Voltage and Frequency Command Combinational Logic
    //========================================================================
    always @(*) begin
        case (state)
            SLEEP: begin
                // Sleep: 0.6V, 50MHz
                voltage_cmd = 4'b0000;  // 0.6V
                freq_cmd    = 4'b0000;  // 50MHz
            end

            LOW: begin
                // Low: 0.75V, 150MHz
                voltage_cmd = 4'b0001;  // 0.75V
                freq_cmd    = 4'b0001;  // 150MHz
            end

            MEDIUM: begin
                // Medium: 0.85V, 300MHz
                voltage_cmd = 4'b0010;  // 0.85V
                freq_cmd    = 4'b0010;  // 300MHz
            end

            HIGH: begin
                // High: 0.95V, 600MHz
                voltage_cmd = 4'b0011;  // 0.95V
                freq_cmd    = 4'b0011;  // 600MHz
            end

            FULL: begin
                // Full: 1.0V, 1000MHz
                voltage_cmd = 4'b0100;  // 1.0V
                freq_cmd    = 4'b0100;  // 1000MHz
            end

            default: begin
                voltage_cmd = 4'b0000;
                freq_cmd    = 4'b0000;
            end
        endcase
    end

endmodule  // vf_lookup

////////////////////////////////////////////////////////////////////////////////
// End of File: vf_lookup.v
////////////////////////////////////////////////////////////////////////////////
