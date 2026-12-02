module PE_LINE #(
    parameter NUM_PE = 14
    parameter DATA_WIDTH = 8
    parameter PSUM_WIDTH = 32
)(
    input wire logic clk, rst_n,
    input wire logic [DATA_WIDTH-1:0] I [0:NUM_PE-1],
    input wire logic [DATA_WIDTH-1:0] W,
    input wire logic A_EN, B_EN,
    input wire logic [PSUM_WIDTH-1:0] C,
    input wire logic [PSUM_WIDTH-1:0] P_EN,
    output wire logic [PSUM_WIDTH-1:0] P_out
);
    generate
        for (i = 0; i < M; i++) begin
            PE #(
                .DATA_WIDTH(DATA_WIDTH),
                .PSUM_WIDTH(PSUM_WIDTH)
            ) pe_inst (
                .clk(clk),
                .rst_n(rst_n),

            )
        end
    endgenerate

endmodule