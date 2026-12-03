
module MUX_N_to_1 #(
    parameter NUM_INPUTS = 15,                                          // Number of MUX inputs
    parameter DATA_WIDTH = 8,                                           // Width of each input
    parameter SEL_WIDTH = (NUM_INPUTS > 1) ? $clog2(NUM_INPUTS) : 1     // Selector Width
)(
    // MUX inputs
    input wire logic [DATA_WIDTH-1:0] data_in [0:NUM_INPUTS-1],

    // Selection signal
    input wire logic [SEL_WIDTH-1:0] sel,

    // MUX output
    output wire logic [DATA_WIDTH-1:0] data_out
);

    always_comb begin
        data_out = '0;

        if (sel < NUM_INPUTS)
            data_out = data_in[sel];
    end

endmodule