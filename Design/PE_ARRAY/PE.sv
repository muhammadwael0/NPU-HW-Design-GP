
module PE #(
    parameter DATA_WIDTH = 8,                      // Input and weight bit width
    parameter PSUM_WIDTH = 32                      // Partial sum bit width
)(
    // Clock and reset
    input wire logic clk,                          // Rising-edge clock
    input wire logic rst_n,                        // Active-low synchronous reset

    // Input operands
    input wire logic [DATA_WIDTH-1:0] I,           // Activation input
    input wire logic [DATA_WIDTH-1:0] W,           // Weight input
    input wire logic I_EN,                         // Activation register enable
    input wire logic W_EN,                         // Weight register enable

    // Operation control
    input wire logic mux_sel,                      // 0: Multiply-Accumulate, 1: Accumulate C
    input wire logic [PSUM_WIDTH-1:0] P_in,        // External partial sum input
    input wire logic P_EN,                         // Partial sum register enable
    input wire logic P_out_flush,                  // Flush P reg

    // Accumulation output
    output wire logic [PSUM_WIDTH-1:0] P_out       // Accumulated partial sum
);

    // Zero detection   :  is_eqz = 1 when I or W equals zero
    wire logic is_eqz = (~|I) | (~|W);

    // Enable I, W, P registers when explicitly enabled and when there is no zero 
    wire logic i_en = ~is_eqz & I_EN;
    wire logic w_en = ~is_eqz & W_EN;
    wire logic p_en = P_EN & (mux_sel | ~p_r2);     // zero_gating only works with mode 0

    // Flush P reg
    wire logic rst_p = P_out_flush | ~rst_n;

    // Pipeline registers for zero detection
    logic p_r1, p_r2;

    always_ff @(posedge clk) begin
        if (~rst_n) begin
            p_r1 <= 1'b0;
            p_r2 <= 1'b0;
        end
        else begin
            p_r1 <= is_eqz;
            p_r2 <= p_r1;
        end
    end
   
    // DSP48E2 operation selection
        // Mode 0: P = P + (I * W)
        // Mode 1: P = P + C
    wire [8:0] dsp_opmode = mux_sel ? 9'b010110000 : 9'b010000101;


    // DSP48E2 operand extension
    wire logic [47:0] dsp_p;

    // Unsigned operand extension
    wire logic [29:0] dsp_a = {3'b111, {(27-DATA_WIDTH){1'b0}}, I};
    wire logic [17:0] dsp_b = {{(18-DATA_WIDTH){W[DATA_WIDTH-1]}}, W};

    // C input extension
    wire logic [47:0] dsp_c = {{(48-PSUM_WIDTH){P_in[PSUM_WIDTH-1]}}, P_in};

    assign P_out = dsp_p[PSUM_WIDTH-1:0];

    // DSP48E2 configuration
    DSP48E2 #(
        .AREG(1),
        .ACASCREG(1),
        .BREG(1),
        .BCASCREG(1),

        .CREG(0),
        .DREG(0),
        .ADREG(0),

        .MREG(1),
        .PREG(1),

        .INMODEREG(0),
        .OPMODEREG(0),
        .ALUMODEREG(0),

        .CARRYINREG(0),
        .CARRYINSELREG(0),

        .A_INPUT("DIRECT"),
        .B_INPUT("DIRECT"),
        .AMULTSEL("A"),
        .BMULTSEL("B"),

        .USE_MULT("MULTIPLY"),
        .USE_SIMD("ONE48")
    ) dsp_inst (
        .CLK(clk),

        // Data inputs
        .A(dsp_a),
        .B(dsp_b),
        .C(dsp_c),

        // Operation control
        .OPMODE(dsp_opmode),
        .ALUMODE(4'b0000),
        .INMODE(5'b00000),
        .CARRYINSEL(3'b000),
        .CARRYIN(1'b0),

        // Cascade inputs
        .CARRYCASCIN(1'b0),
        .MULTSIGNIN(1'b0),

        // Clock enables
        .CEA1(1'b0),
        .CEA2(i_en),
        .CEB1(1'b0),
        .CEB2(w_en),
        .CEALUMODE(1'b1),
        .CEINMODE(1'b1),
        .CEC(1'b1),
        .CECARRYIN(1'b0),
        .CECTRL(1'b1),
        .CED(1'b0),
        .CEM(1'b1),
        .CEP(p_en),

        // Active-high DSP reset signals
        .RSTA(~rst_n),
        .RSTALLCARRYIN(~rst_n),
        .RSTALUMODE(~rst_n),
        .RSTB(~rst_n),
        .RSTC(~rst_n),
        .RSTCTRL(~rst_n),
        .RSTD(~rst_n),
        .RSTINMODE(~rst_n),
        .RSTM(~rst_n),
        .RSTP(rst_p),

        // Output
        .P(dsp_p)
    );

endmodule
