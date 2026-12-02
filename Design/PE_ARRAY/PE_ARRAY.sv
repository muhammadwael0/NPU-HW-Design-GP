
module PE_ARRAY #(
    parameter PELINE_NUM  = 16,                                                // Number of PE Lines (Columns)
    parameter PE_NUM      = 14,                                                // Number of PEs per Line (Rows)
    parameter DATA_WIDTH  = 8,                                                 // Activation and weight bit width
    parameter PSUM_WIDTH  = 32                                                 // Partial sum bit width
)(
    // Clock and reset
    input wire logic clk,                                                      // Rising-edge clock
    input wire logic rst_n,                                                    // Active-low synchronous reset

    // Input operands
    input wire logic [DATA_WIDTH-1:0] I [0:PELINE_NUM-1][0:PE_NUM-1],          // Activation inputs for all PE Lines
    input wire logic [DATA_WIDTH-1:0] W [0:PELINE_NUM-1],                      // Weight input for each PE Line

    // Row and Column enables
    input wire logic PE_ROW_EN [0:PE_NUM-1],                                   // Enables or disables all PEs from the same row
    input wire logic PE_COL_EN [0:PELINE_NUM-1],                               // Enables or disables all PEs within Line (same column)

    // PE operation control
    input wire logic mux_sel,                                                  // 0: MAC operation, 1: Accumulate
    input wire logic [PSUM_WIDTH-1:0] bias_in,                                 // bias input
    input wire logic sh_out,                                                   // Enables shifting of partial sums in PE Lines
    input wire logic swap_flush,                                               // Transfers PE accumulators to shift registers and flushes accumulators

    // Serial outputs from all PE Lines
    output wire logic [PSUM_WIDTH-1:0] P_out [0:PELINE_NUM-1]                  // Serial psum output from PE Lines
);
    
    // Enable matrix for all PEs
    wire logic pe_en [PELINE_NUM-1:0][PE_NUM-1:0];

    genvar i, j;

    // Generate PE enable matrix using Row and Column enables
    generate
        for (i = 0; i < PELINE_NUM; i++) begin : COL_GEN
            for (j = 0; j < PE_NUM; j++) begin : ROW_GEN
                assign pe_en[i][j] = PE_COL_EN[i] & PE_ROW_EN[j];
            end
        end
    endgenerate

    // Generate all PE Lines
    generate
        for (i = 0; i < PELINE_NUM; i++) begin : PE_LINE_ARRAY

            PE_LINE #(
                .PE_NUM     (PE_NUM),
                .DATA_WIDTH (DATA_WIDTH),
                .PSUM_WIDTH (PSUM_WIDTH)
            ) pe_line_inst (
                .clk       (clk),
                .rst_n     (rst_n),

                .I         (I[i]),
                .W         (W[i]),

                .mux_sel   (mux_sel),
                .bias_in   (bias_in),
                .PE_EN      (pe_en[i]),

                .sh_out    (sh_out),
                .swap_flush(swap_flush),

                .P_out     (P_out[i])
            );

        end
    endgenerate

endmodule