
module single_buffer #(
    parameter INOUT_NUM  = 14,                                          // Number of read output ports
    parameter BANKS_NUM  = 15,                                          // Number of memory banks
    parameter DATA_WIDTH = 8,                                           // Data width per memory word
    parameter ADDR_WIDTH = 10,                                          // Address width per bank

    localparam SEL_WIDTH = (BANKS_NUM > 1) ? $clog2(BANKS_NUM) : 1      // Bank selection width
)(
    // Clock and reset
    input  wire logic clk,                                              // Rising-edge clock
    input  wire logic rst_n,                                            // Active-low synchronous reset

    // Memory bank control
    input  wire logic en [0:BANKS_NUM-1],                               // Bank enable
    input  wire logic we [0:BANKS_NUM-1],                               // Bank write enable

    // Memory bank addresses
    input  wire logic [ADDR_WIDTH-1:0] addr [0:BANKS_NUM-1],

    // Memory bank input data
    input  wire logic [DATA_WIDTH-1:0] data_in [0:BANKS_NUM-1],

    // Read bank selection for each output port
    input  wire logic [SEL_WIDTH-1:0] read_sel [0:INOUT_NUM-1],

    // Read data outputs
    output wire logic [DATA_WIDTH-1:0] data_out [0:INOUT_NUM-1]
);

    // Outputs of all memory banks
    wire logic [DATA_WIDTH-1:0] bram_dout [0:BANKS_NUM-1];

    // Memory banks
    genvar bank_idx;
    generate
        for (bank_idx = 0; bank_idx < BANKS_NUM; bank_idx++) begin : BRAM_GEN

            BRAM_WRAPPER #(
                .ADDR_WIDTH  (ADDR_WIDTH),
                .DATA_WIDTH  (DATA_WIDTH),
            ) bram_inst (
                .clk   (clk),
                .rst_n (rst_n),

                .en    (en[bank_idx]),
                .we    (we[bank_idx]),

                .addr  (addr[bank_idx]),
                .din   (data_in[bank_idx]),
                .dout  (bram_dout[bank_idx])
            );
        end
    endgenerate

    // Read multiplexers
    genvar mux_idx;
    generate
        for (mux_idx = 0; mux_idx < INOUT_NUM; mux_idx++) begin : MUX_GEN

            MUX_N_to_1 #(
                .NUM_INPUTS (BANKS_NUM),
                .DATA_WIDTH (DATA_WIDTH)
            ) mux_inst (
                .data_in  (bram_dout),
                .sel      (read_sel[mux_idx]),
                .data_out (data_out[mux_idx])
            );
        end
    endgenerate

endmodule