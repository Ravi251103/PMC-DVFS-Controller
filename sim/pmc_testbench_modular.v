`timescale 1ns/1ps
//------------------------------------------------------------------------------
// Testbench: pmc_testbench
//
// Purpose:
//   Verifies the Power Management Controller (PMC) with DVFS logic
//   using instruction-level workload abstraction.
//
// Key idea:
//   Instead of integrating a full CPU, instruction pulses are generated
//   to emulate retired instructions over a fixed measurement window.
//   This is a standard early-stage SoC verification technique.
//------------------------------------------------------------------------------

module pmc_testbench;

    //==========================================================================
    // SIGNAL DECLARATIONS
    //==========================================================================

    reg                 clk;            // System clock
    reg                 rst_n;            // Active-low reset
    reg                 instr_pulse;     // One pulse = one retired instruction

    // sync_window:
    // Pulsed high for one cycle to indicate the start of a new
    // workload measurement window inside the PMC.
    // This mimics performance-counter sampling intervals in real CPUs.
    reg                 sync_window;

    // Configuration interface (CSR-style access)
    reg  [7:0]          config_addr;
    reg  [31:0]         config_data_in;
    reg                 config_we;
    reg                 config_re;
    wire [31:0]         config_data_out;

    // DVFS outputs
    wire [3:0]          voltage_cmd;     // Digital voltage control
    wire [3:0]          freq_cmd;         // Digital frequency control
    wire [2:0]          current_state;    // Current DVFS FSM state
    wire [10:0]         workload_metric;  // Computed workload percentage

    integer             i;

    //==========================================================================
    // DUT INSTANTIATION
    //==========================================================================

    // Instantiate the PMC core.
    // The DUT internally integrates:
    //  - Instruction counter
    //  - Workload calculator
    //  - DVFS FSM
    //  - Voltage/Frequency lookup table
    pmc_core dut (
        .clk                (clk),
        .rst_n              (rst_n),
        .instr_pulse        (instr_pulse),
        .sync_window        (sync_window),
        .config_addr        (config_addr),
        .config_data_in     (config_data_in),
        .config_we          (config_we),
        .config_re          (config_re),
        .config_data_out    (config_data_out),
        .voltage_cmd        (voltage_cmd),
        .freq_cmd           (freq_cmd),
        .current_state      (current_state),
        .workload_metric    (workload_metric)
    );

    //==========================================================================
    // CLOCK GENERATION
    //==========================================================================

    // Generates a 100 MHz clock:
    //   Period = 10 ns → 100 MHz
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    //==========================================================================
    // INSTRUCTION INJECTION TASK
    //==========================================================================

    // inject_instructions:
    // Generates exactly `num_instructions` pulses over a fixed
    // 1000-cycle measurement window.
    //
    // Why this method?
    // - Pulses are evenly distributed (not bursty)
    // - Ensures deterministic and repeatable workload modeling
    // - Emulates average CPU utilization accurately
    //
    // Example:
    //   num_instructions = 500
    //   → 500 pulses over 1000 cycles
    //   → ~50% CPU utilization
    task inject_instructions;
        input integer num_instructions;

        integer i;
        integer quota_prev;
        integer quota_now;
        integer pulses;  // Debug counter

        begin
            pulses = 0;

            for (i = 0; i < 1000; i = i + 1) begin
                // Calculate how many pulses should have occurred
                // up to the current cycle
                quota_prev = (i       * num_instructions) / 1000;
                quota_now  = ((i + 1) * num_instructions) / 1000;

                // Generate a pulse only when quota increases
                if (quota_now > quota_prev) begin
                    instr_pulse = 1'b1;
                    pulses = pulses + 1;
                end else begin
                    instr_pulse = 1'b0;
                end

                @(posedge clk);
            end

            instr_pulse = 1'b0;

            // Debug message to confirm pulse count
            $display("inject_instructions(%0d) generated %0d pulses",
                     num_instructions, pulses);
        end
    endtask

    //==========================================================================
    // MEASUREMENT WINDOW ALIGNMENT TASK
    //==========================================================================

    // start_new_window:
    // Pulses sync_window high for one cycle.
    // This tells the PMC to reset its instruction counter
    // and start a fresh workload measurement window.
    task start_new_window;
        begin
            sync_window = 1'b1;
            @(posedge clk);
            sync_window = 1'b0;
        end
    endtask

    //==========================================================================
    // MAIN TEST SEQUENCE
    //==========================================================================

    initial begin
        // Enable waveform dumping for GTKWave / Vivado
        $dumpfile("pmc_sim.vcd");
        $dumpvars(0, pmc_testbench);

        $display("\n================================================================================");
        $display("PMC DVFS TESTBENCH - Modular Architecture");
        $display("================================================================================\n");

        //--------------------------------------------------------------------------
        // Reset and initialization
        //--------------------------------------------------------------------------
        rst_n           = 1'b0;
        config_addr     = 8'h0;
        config_data_in  = 32'h0;
        config_we       = 1'b0;
        config_re       = 1'b0;
        instr_pulse     = 1'b0;
        sync_window     = 1'b0;

        repeat(10) @(posedge clk);
        rst_n = 1'b1;
        repeat(5) @(posedge clk);

        //--------------------------------------------------------------------------
        // Test 1: Initialization check
        //--------------------------------------------------------------------------
        $display("Test 1: INITIALIZATION");
        if (current_state == 3'b000 &&
            voltage_cmd  == 4'b0000 &&
            freq_cmd     == 4'b0000) begin
            $display("  ✓ PASS: PMC initialized to Sleep state\n");
        end else begin
            $display("  ✗ FAIL: PMC initialization error\n");
        end

        //--------------------------------------------------------------------------
        // Test 2: Low workload (~10%)
        //--------------------------------------------------------------------------
        $display("Test 2: LOW WORKLOAD (10%%)");
        start_new_window();
        inject_instructions(100);
        repeat(10) @(posedge clk);

        $display("  State: %d, Workload: %d%%, V_cmd: %d, F_cmd: %d",
                 current_state, workload_metric, voltage_cmd, freq_cmd);

        // Expect Sleep / Low-power state
        if (current_state == 3'b000)
            $display("  ✓ PASS\n");
        else
            $display("  ✗ FAIL\n");

        repeat(100) @(posedge clk);

        //--------------------------------------------------------------------------
        // Test 3: Medium workload (~50%)
        //--------------------------------------------------------------------------
        $display("Test 3: MEDIUM WORKLOAD (50%%)");
        start_new_window();
        inject_instructions(500);
        repeat(10) @(posedge clk);

        if (current_state == 3'b010)
            $display("  ✓ PASS\n");
        else
            $display("  ✗ FAIL\n");

        repeat(100) @(posedge clk);

        //--------------------------------------------------------------------------
        // Test 4: High workload (~90%)
        //--------------------------------------------------------------------------
        $display("Test 4: HIGH WORKLOAD (90%%)");
        start_new_window();
        inject_instructions(900);
        repeat(10) @(posedge clk);

        if (current_state == 3'b100)
            $display("  ✓ PASS\n");
        else
            $display("  ✗ FAIL\n");

        repeat(100) @(posedge clk);

        //--------------------------------------------------------------------------
        // Test 5: Dynamic workload ramp
        //--------------------------------------------------------------------------
        $display("Test 5: DYNAMIC WORKLOAD RAMP (0%% → 50%% → 95%%)");

        start_new_window();
        inject_instructions(0);
        repeat(10) @(posedge clk);
        $display("    0%%:   State %d", current_state);

        start_new_window();
        inject_instructions(500);
        repeat(10) @(posedge clk);
        $display("    50%%:  State %d", current_state);

        start_new_window();
        inject_instructions(950);
        repeat(10) @(posedge clk);
        $display("    95%%:  State %d", current_state);

        //--------------------------------------------------------------------------
        // Test 6: Register access verification
        //--------------------------------------------------------------------------
        $display("Test 6: REGISTER ACCESS");

        config_addr = 8'h00;
        config_re   = 1'b1;
        @(posedge clk);
        config_re   = 1'b0;
        @(posedge clk);

        config_addr     = 8'h01;
        config_data_in  = 32'd40;
        config_we       = 1'b1;
        @(posedge clk);
        config_we       = 1'b0;

        config_re = 1'b1;
        @(posedge clk);
        config_re = 1'b0;

        if (config_data_out[10:0] == 11'd40)
            $display("  ✓ PASS: Register write/read verified\n");
        else
            $display("  ✗ FAIL\n");

        //--------------------------------------------------------------------------
        // Test 7: Hysteresis behavior
        //--------------------------------------------------------------------------
        $display("Test 7: HYSTERESIS");

        // First push workload above high threshold
        start_new_window();
        inject_instructions(850);
        repeat(10) @(posedge clk);
        $display("  Step 1 (85%%): State %d", current_state);

        // Slightly reduce workload but expect state to remain high
        start_new_window();
        inject_instructions(820);
        repeat(10) @(posedge clk);
        $display("  Step 2 (82%%): State %d", current_state);

        if (current_state == 3'b011)
            $display("  ✓ PASS: Hysteresis works\n");
        else
            $display("  ✗ FAIL\n");

        $display("================================================================================");
        $display("PMC DVFS TESTBENCH - SIMULATION COMPLETE");
        $display("================================================================================\n");

        $finish;
    end

endmodule
