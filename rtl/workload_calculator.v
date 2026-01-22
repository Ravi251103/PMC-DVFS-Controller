//=============================================================
// Module: workload_calculator
// Description:
//   Converts instruction count into workload percentage
//   used by the DVFS FSM for state decisions.
//=============================================================

`timescale 1ns/1ps

// WORKLOAD CALCULATION LOGIC:
 // - Instruction count over a fixed window is converted to %
 // - This abstracts real CPU utilization (IPC, stalls, cache misses)
 // - Percentage-based metric keeps DVFS policy technology-agnostic

module workload_calculator (
    input           clk,
    input           rst_n,
    input  [31:0]   instr_count,       // pulses in the last completed window
    input           window_expired,    // 1 for one cycle after window completes

    output reg [10:0] workload_percent // 0–100 (%)
);

    reg [31:0] workload_tmp;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            workload_percent <= 11'd0;
        end else if (window_expired) begin
            // workload = (instr_count * 100) / 1000
            workload_tmp = (instr_count * 32'd100) / 32'd1000;

            if (workload_tmp > 32'd100)
                workload_percent <= 11'd100;
            else
                workload_percent <= workload_tmp[10:0];
        end
        // else: hold previous workload_percent
    end

endmodule  // workload_calculator

