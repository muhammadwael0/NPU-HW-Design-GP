

module NPU_Wrapper #(
    // PE Array configuration
    parameter PELINE_NUM = 16,
    parameter PE_NUM     = 14,
    parameter PSUM_WIDTH = 32,

    // Input Buffer configuration
    parameter PELINE_BUFF_NUM = 16,
    parameter BANKS_NUM       = 15,
    parameter ADDR_WIDTH      = 10,

    // Shared data configuration
    parameter DATA_WIDTH = 8,
    parameter INOUT_NUM  = 14,

    // Selection widths
    localparam BANK_SEL_WIDTH =
        (BANKS_NUM > 1) ? $clog2(BANKS_NUM) : 1,

    localparam BUFF_SEL_WIDTH =
        (PELINE_BUFF_NUM > 1) ? $clog2(PELINE_BUFF_NUM) : 1
)(
    // Clock and reset
    input wire logic clk,
    input wire logic rst_n,

    // Input Buffer control and data
    input wire logic en [0:PELINE_BUFF_NUM-1][0:BANKS_NUM-1],
    input wire logic we [0:PELINE_BUFF_NUM-1][0:BANKS_NUM-1],

    input wire logic [ADDR_WIDTH-1:0] addr [0:BANKS_NUM-1],

    input wire logic [DATA_WIDTH-1:0] data_in
        [0:PELINE_BUFF_NUM-1][0:BANKS_NUM-1],

    input wire logic [BANK_SEL_WIDTH-1:0] read_sel
        [0:INOUT_NUM-1],

    input wire logic [BUFF_SEL_WIDTH-1:0] buff_sel,

    // Broadcast / Unicast selection
    input wire logic sel_mode,

    // PE weights
    input wire logic [DATA_WIDTH-1:0] W
        [0:PELINE_NUM-1],

    // Partial sum outputs
    output wire logic [PSUM_WIDTH-1:0] P_out
        [0:PELINE_NUM-1]
);

    // ============================================================
    // Input Buffer Outputs
    // ============================================================

    wire logic [DATA_WIDTH-1:0] data_out_ucast
        [0:PELINE_BUFF_NUM-1][0:INOUT_NUM-1];

    wire logic [DATA_WIDTH-1:0] data_out_bcast
        [0:INOUT_NUM-1];


    // ============================================================
    // PE Array Signals
    // ============================================================

    wire logic [DATA_WIDTH-1:0] pe_I
        [0:PELINE_NUM-1][0:PE_NUM-1];

    wire logic PE_ROW_EN [0:PE_NUM-1];
    wire logic PE_COL_EN [0:PELINE_NUM-1];

    wire logic mux_sel;
    wire logic [PSUM_WIDTH-1:0] bias_in;

    wire logic sh_out;
    wire logic swap_flush;


    // ============================================================
    // Input Buffer Instance
    // ============================================================

    input_buffer #(
        .BUFF_NUM   (PELINE_BUFF_NUM),
        .INOUT_NUM  (INOUT_NUM),
        .BANKS_NUM  (BANKS_NUM),
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) input_buffer_inst (

        .clk            (clk),
        .rst_n          (rst_n),

        .en             (en),
        .we             (we),

        .addr           (addr),
        .data_in        (data_in),

        .read_sel       (read_sel),
        .buff_sel       (buff_sel),

        .data_out_ucast (data_out_ucast),
        .data_out_bcast (data_out_bcast)
    );


    // ============================================================
    // Broadcast-Unicast Selection
    // ============================================================

    for (genvar i = 0; i < PELINE_NUM; i++) begin : INPUT_MUX_GEN

        for (genvar j = 0; j < PE_NUM; j++) begin : PE_INPUT_GEN

            assign pe_I[i][j] =
                sel_mode ? data_out_ucast[i][j]
                         : data_out_bcast[j];

        end

    end


    // ============================================================
    // PE Control Signals
    // ============================================================

    // Enable all PE rows and columns.
    for (genvar i = 0; i < PELINE_NUM; i++) begin : PE_COL_EN_GEN
        assign PE_COL_EN[i] = 1'b1;
    end

    for (genvar j = 0; j < PE_NUM; j++) begin : PE_ROW_EN_GEN
        assign PE_ROW_EN[j] = 1'b1;
    end

    // MAC operation
    assign mux_sel = 1'b0;

    // Unused control inputs
    assign bias_in    = '0;
    assign sh_out     = 1'b0;
    assign swap_flush = 1'b0;


    // ============================================================
    // PE Array Instance
    // ============================================================

    PE_ARRAY #(
        .PELINE_NUM (PELINE_NUM),
        .PE_NUM     (PE_NUM),
        .DATA_WIDTH (DATA_WIDTH),
        .PSUM_WIDTH (PSUM_WIDTH)
    ) pe_array_inst (

        .clk        (clk),
        .rst_n      (rst_n),

        .I          (pe_I),
        .W          (W),

        .PE_ROW_EN  (PE_ROW_EN),
        .PE_COL_EN  (PE_COL_EN),

        .mux_sel    (mux_sel),
        .bias_in    (bias_in),

        .sh_out     (sh_out),
        .swap_flush (swap_flush),

        .P_out      (P_out)
    );

endmodule

