
module PE_tb;

    // Parameters
    localparam DATA_WIDTH = 8;
    localparam PSUM_WIDTH = 32;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Input operands
    logic [DATA_WIDTH-1:0] I, W;
    logic I_EN, W_EN;

    // Operation control
    logic mux_sel;
    logic signed [PSUM_WIDTH-1:0] C;
    logic P_EN;

    // Output
    wire [PSUM_WIDTH-1:0] P_out;

    // Expected result
    logic [31:0] expected_p;
    logic signed [63:0] product;

    // DUT
    PE #(
        .DATA_WIDTH(DATA_WIDTH),
        .PSUM_WIDTH(PSUM_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .I(I),
        .W(W),
        .I_EN(I_EN),
        .W_EN(W_EN),

        .mux_sel(mux_sel),
        .C(C),
        .P_EN(P_EN),

        .P_out(P_out)
    );

    // Clock generation: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;


    // ---------------------------------------------------------
    // Transaction task
    // ---------------------------------------------------------
    // Mode 0: P = P + (I * W)
    // Mode 1: P = P + C
    //
    // Inputs are captured at E0.
    // MREG captures the multiplication at E1.
    // PREG captures the ALU result at E2.
    // ---------------------------------------------------------

    task automatic run_transaction(
        input logic mode,
        input logic [7:0] activation,
        input logic signed [7:0] weight,
        input logic signed [31:0] bias,
        input logic p_enable
    );

        logic valid_operation;

        begin

            // Drive operands before E0
            @(negedge clk);

            I    = activation;
            W    = weight;

            I_EN = 1'b1;
            W_EN = 1'b1;

            // E0: Capture operands and zero flag
            @(posedge clk);

            // E1: Capture multiplier result
            @(posedge clk);

            // Drive ALU control before E2
            @(negedge clk);

            mux_sel = mode;
            C       = bias;
            P_EN    = p_enable;

            // E2: Capture ALU result into PREG
            @(posedge clk);
            #1;

            // Check whether the operation should update P
            valid_operation = (activation != 0) &&
                              (weight != 0) &&
                              p_enable;

            if (valid_operation) begin

                if (mode == 1'b0) begin

                    // Unsigned activation x signed weight
                    product = $signed({1'b0, activation});
                    product = product * $signed(weight);

                    expected_p = expected_p + product[31:0];

                end
                else begin

                    // Signed bias accumulation
                    expected_p = expected_p + bias;

                end

            end

            // Compare DUT output against expected result
            if (P_out !== expected_p) begin

                $error(
                    "TEST FAILED: Mode=%0d I=%0d W=%0d C=%0d P_EN=%0d",
                    mode, activation, weight, bias, p_enable
                );

                $display("Expected = %h", expected_p);
                $display("Actual   = %h", P_out);

                $fatal;

            end
            else begin

                $display(
                    "PASS: Mode=%0d I=%0d W=%0d C=%0d P=%0d",
                    mode, activation, weight, bias, P_out
                );

            end

            // Disable enables before the next transaction
            I_EN = 1'b0;
            W_EN = 1'b0;
            P_EN = 1'b0;

        end

    endtask


    // ---------------------------------------------------------
    // Main test sequence
    // ---------------------------------------------------------

    initial begin

        // Initial values
        rst_n    = 1'b0;

        I        = '0;
        W        = '0;

        I_EN     = 1'b0;
        W_EN     = 1'b0;

        mux_sel  = 1'b0;
        C        = '0;
        P_EN     = 1'b0;

        expected_p = '0;

        // Reset
        repeat (3) @(posedge clk);
        #1;

        if (P_out !== 32'h00000000)
            $fatal(1, "RESET FAILED");

        $display("\n========== RESET PASSED ==========\n");

        rst_n = 1'b1;


        // Test 1: Basic multiplication
        run_transaction(0, 8'd10, 8'sd3,  0, 1);


        // Test 2: Negative weight
        run_transaction(0, 8'd255, -8'sd2, 0, 1);


        // Test 3: Maximum activation and minimum weight
        run_transaction(0, 8'd128, -8'sd128, 0, 1);


        // Test 4: Positive weight
        run_transaction(0, 8'd200, 8'sd100, 0, 1);


        // Test 5: Bias accumulation
        run_transaction(1, 8'd10, 8'sd5, 32'sd1000, 1);


        // Test 6: Negative bias
        run_transaction(1, 8'd10, 8'sd5, -32'sd500, 1);


        // Test 7: P_EN disabled
        run_transaction(0, 8'd7, 8'sd9, 0, 0);


        // Test 8: Zero activation
        run_transaction(0, 8'd0, 8'sd12, 0, 1);


        // Test 9: Zero weight
        run_transaction(0, 8'd15, 8'sd0, 0, 1);


        // Test 10: Large positive accumulation
        run_transaction(0, 8'd255, 8'sd127, 0, 1);


        // Test 11: Large negative bias
        run_transaction(1, 8'd10, 8'sd5, -32'sd100000, 1);


        $display("\n==================================");
        $display("       ALL TESTS PASSED");
        $display("==================================\n");

        $finish;

    end

endmodule
