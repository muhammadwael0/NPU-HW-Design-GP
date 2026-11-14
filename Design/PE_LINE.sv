module PE_LINE #(parameter M = 14)(
    input wire logic clk, rst_n,
    input wire logic [7:0] A [0:M-1],
    input wire logic [7:0] B [0:M-1],
    input wire logic A_EN, B_EN,
    input wire logic [31:0] C,
    input wire logic [31:0] P_EN,
    output wire logic [31:0] P_out
);
    generate
        for (i = 0; i < M; i++) begin
            PE pe_inst (
                
            )
        end
    endgenerate

endmodule