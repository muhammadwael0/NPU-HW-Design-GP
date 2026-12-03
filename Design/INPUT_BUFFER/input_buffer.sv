
module input_buffer #(
    parameter BUFF_NUM   = 16,                                  // Number of buffers
    parameter INOUT_NUM  = 14,                                  // Number of read output ports
    parameter BANKS_NUM  = 15,                                  // Banks per buffer
    parameter DATA_WIDTH = 8,                                   // Data width per word
    parameter ADDR_WIDTH = 10,                                  // Address width per bank

    localparam BANK_SEL_WIDTH = (BANKS_NUM > 1) ? $clog2(BANKS_NUM) : 1,
    localparam BUFF_SEL_WIDTH = (BUFF_NUM > 1) ? $clog2(BUFF_NUM) : 1
)(
    // Clock and reset
    input wire logic clk,                                               // Rising-edge clock
    input wire logic rst_n,                                             // Active-low synchronous reset

    // Buffer control
    input wire logic en [0:BUFF_NUM-1][0:BANKS_NUM-1],                  // Bank enable
    input wire logic we [0:BUFF_NUM-1][0:BANKS_NUM-1],                  // Write enable

    // Shared memory addresses
    input wire logic [ADDR_WIDTH-1:0] addr [0:BANKS_NUM-1],             // Bank addresses

    // Buffer input data
    input wire logic [DATA_WIDTH-1:0] data_in [0:BUFF_NUM-1][0:BANKS_NUM-1],

    // Shared bank selection
    input wire logic [BANK_SEL_WIDTH-1:0] read_sel [0:INOUT_NUM-1],

    // Broadcast buffer selection
    input wire logic [BUFF_SEL_WIDTH-1:0] buff_sel,

    // Unicast outputs
    output wire logic [DATA_WIDTH-1:0] data_out_ucast [0:BUFF_NUM-1][0:INOUT_NUM-1],

    // Broadcast outputs
    output wire logic [DATA_WIDTH-1:0] data_out_bcast [0:INOUT_NUM-1]
);

    // Outputs of all buffers
    wire logic [DATA_WIDTH-1:0] buffer_dout [0:BUFF_NUM-1][0:INOUT_NUM-1];

    // Transposed inputs for broadcast MUXes
    wire logic [DATA_WIDTH-1:0] mux_in [0:INOUT_NUM-1][0:BUFF_NUM-1];


    // Single buffer instances
    genvar buff_idx;
    generate
        for (buff_idx = 0; buff_idx < BUFF_NUM; buff_idx++) begin : BUFFER_GEN

            single_buffer #(
                .INOUT_NUM  (INOUT_NUM),
                .BANKS_NUM  (BANKS_NUM),
                .DATA_WIDTH (DATA_WIDTH),
                .ADDR_WIDTH (ADDR_WIDTH)
            ) buffer_inst (
                .clk      (clk),
                .rst_n    (rst_n),

                .en       (en[buff_idx]),
                .we       (we[buff_idx]),

                .addr     (addr),
                .data_in  (data_in[buff_idx]),
                .read_sel (read_sel),

                .data_out (buffer_dout[buff_idx])
            );

        end
    endgenerate

    // Unicast output connections
    genvar i, j;
    generate
        for (i = 0; i < BUFF_NUM; i++) begin : UCAST_GEN
            for (j = 0; j < INOUT_NUM; j++) begin : UCAST_PORT_GEN

                assign data_out_ucast[i][j] = buffer_dout[i][j];

            end
        end
    endgenerate


    // Broadcast MUX input connections
    generate
        for (i = 0; i < INOUT_NUM; i++) begin : MUX_INPUT_GEN
            for (j = 0; j < BUFF_NUM; j++) begin : BUFFER_MAP

                assign mux_in[i][j] = buffer_dout[j][i];

            end
        end
    endgenerate

    // Broadcast output multiplexers
    generate
        for (i = 0; i < INOUT_NUM; i++) begin : OUTPUT_MUX_GEN

            MUX_N_to_1 #(
                .NUM_INPUTS (BUFF_NUM),
                .DATA_WIDTH (DATA_WIDTH)
            ) mux_inst (
                .data_in  (mux_in[i]),
                .sel      (buff_sel),
                .data_out (data_out_bcast[i])
            );

        end
    endgenerate

endmodule

