
module PE_LINE #(
    parameter PE_NUM      = 14,                         // Number of Processing Elements
    parameter DATA_WIDTH  = 8,                          // Activation and weight bit width
    parameter PSUM_WIDTH  = 32                          // Partial sum bit width
)(
    // Clock and reset
    input wire logic clk,                               // Rising-edge clock
    input wire logic rst_n,                             // Active-low synchronous reset

    // Input operands
    input wire logic [DATA_WIDTH-1:0] I [0:PE_NUM-1],   // Individual activation input for each PE
    input wire logic [DATA_WIDTH-1:0] W,                // Weight input shared across all PEs

    // PE operation control
    input wire logic mux_sel,                           // 0: Multiply-Accumulate, 1: Accumulate P_in
    input wire logic [PSUM_WIDTH-1:0] bias_in,          // Bias
    input wire logic PE_EN [0:PE_NUM-1],                // PE_LINE enablefor each PE
    input wire logic sh_out,                            // Enable shifting of partial sums
    input wire logic swap_flush,                        // Transfer PE accumulators to shift registers and flush PE accumulators

    // Serial output
    output wire logic [PSUM_WIDTH-1:0] P_out            // Serial partial sum output
);

    // Psum shift registers
    logic [PSUM_WIDTH-1:0] p_reg [0:PE_NUM-1];

    // PE outputs
    wire logic [PSUM_WIDTH-1:0] p_out [0:PE_NUM-1];

    // Processing Element Line
    genvar i;
    generate
        for (i = 0; i < PE_NUM; i++) begin : PE_LINE
            PE #(
                .DATA_WIDTH (DATA_WIDTH),
                .PSUM_WIDTH (PSUM_WIDTH)
            ) pe_inst (
                .clk(clk),
                .rst_n(rst_n),

                .I(I[i]),
                .W(W),

                .mux_sel(mux_sel),
                .P_in(bias_in),
                .PE_EN(PE_EN[i]),
                .P_out_flush(swap_flush),

                .P_out(p_out[i])
            );
        end
    endgenerate


    // Psum Shift Register
    integer j;

    always_ff @(posedge clk) begin

        if (~rst_n) begin
            // Clear all shift registers
            for (j = 0; j < PE_NUM; j++)
                p_reg[j] <= '0;
        end

        // Swap: Transfer PE accumulators into shift registers
        // Flush: reset PE accumulators
        else if (swap_flush) begin
            for (j = 0; j < PE_NUM; j++)
                p_reg[j] <= p_out[j];
        end

        // Shift data towards p_reg[0] (serial output)
        else if (sh_out) begin
            for (j = 0; j < PE_NUM-1; j++)
                p_reg[j] <= p_reg[j+1];
        end
    end

    // Serial Output
    assign P_out = p_reg[0];

endmodule
