
module weight_buffer #(
    parameter BANKS_NUM  = 16,                                          // Number of memory banks depends on PE_LINE_NUM
    parameter DATA_WIDTH = 8,                                           // Data width per memory word
    parameter ADDR_WIDTH = 10,                                          // Address width per bank
)(
    // Clock and reset
    input  wire logic clk,                                              // Rising-edge clock
    input  wire logic rst_n,                                            // Active-low synchronous reset

    // Memory bank control
    input  wire logic en [0:BANKS_NUM-1],                               // Bank enable
    input  wire logic we [0:BANKS_NUM-1],                               // Bank write enable

    // Memory bank addresses
    input  wire logic [ADDR_WIDTH-1:0] addr,

    // Memory bank input data
    input  wire logic [DATA_WIDTH-1:0] data_in [0:BANKS_NUM-1],

    // Read data outputs
    output wire logic [DATA_WIDTH-1:0] data_out [0:BANKS_NUM-1]
);

    // Memory banks
    genvar bank_idx;
    generate
        for (bank_idx = 0; bank_idx < BANKS_NUM; bank_idx++) begin : BRAM_GEN

            SBRAM #(
                .ADDR_WIDTH  (ADDR_WIDTH),
                .DATA_WIDTH  (DATA_WIDTH)
            ) bram_inst (
                .clk   (clk),
                .rst_n (rst_n),

                .en    (en[bank_idx]),
                .we    (we[bank_idx]),

                .addr  (addr),
                .din   (data_in[bank_idx]),
                .dout  (data_out[bank_idx])
            );
        end
    endgenerate

endmodule