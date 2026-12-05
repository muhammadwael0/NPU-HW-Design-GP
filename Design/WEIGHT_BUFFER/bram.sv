
module SBRAM #(
    parameter ADDR_WIDTH  = 10,                                 // Address width
    parameter DATA_WIDTH  = 8,                                  // Data width

    parameter DEPTH = (2**ADDR_WIDTH)                          // Memory Depth
)(
    // Clock and reset
    input wire logic clk,                                       // Rising-edge clock
    input wire logic rst_n,                                     // Active-low synchronous reset

    // Memory control
    input wire logic en,                                        // Memory access enable
    input wire logic we,                                        // Write enable

    // Memory address
    input wire logic [ADDR_WIDTH-1:0] addr,

    // Memory data
    input wire logic [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout
);

    // Memory array
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Synchronous read and write
    always_ff @(posedge clk) begin

        if (~rst_n) begin
            dout <= '0;
        end
        else if (en) begin
            if (we) begin
                mem[addr] <= din;
            end

            dout <= mem[addr];
        end
    end

endmodule