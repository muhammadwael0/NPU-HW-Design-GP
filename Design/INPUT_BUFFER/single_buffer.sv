
module single_buffer #(
    parameter INOUT_NUM  = 14,                                                                                           
    parameter BANKS_NUM  = 15,                                           
    parameter DATA_WIDTH = 8,       // Data width of each memory location
    parameter ADDR_WIDTH = 12,      // Address bus width

    parameter MEMORY_DEPTH = (1 << ADDR_WIDTH) * DATA_WIDTH,
    localparam SEL_WIDTH = $clog2(BANKS_NUM)

)(
    input wire logic clk,
    input wire logic en,             
    input wire logic we,

    input wire logic [ADDR_WIDTH-1:0] addr [0:BANKS_NUM-1],

    input wire logic [DATA_WIDTH-1:0] data_in [0:INOUT_NUM-1],
    input wire logic [DATA_WIDTH-1:0] sel [0:INOUT_NUM-1],

    output wire logic [DATA_WIDTH-1:0] data_out [0:INOUT_NUM-1]
);

    genvar i;

    generate
        for (i = 0; i < INOUT_NUM; i++) begin : MUX_GEN
            MUX_N_to_1 #(
                .NUM_INPUTS(BANKS_NUM),
                .DATA_WIDTH(DATA_WIDTH)
            ) mux_inst (
                .data_in(),
                .sel(),
                .data_out()
            )
        end
    endgenerate


    generate
        for (i = 0; i < M; i++) begin : BRAM_GEN

    endgenerate

endmodule