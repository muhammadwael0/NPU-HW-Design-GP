module PE (
    input wire logic clk, rst_n,
    input wire logic [7:0] I, W,
    input wire logic I_EN, W_EN,
    input wire logic mux_sel,
    input wire logic [31:0] C,
    input wire logic P_EN,
    output wire logic [31:0] P_out
);
    // check zero gating 
    // is_eqz = 1 if (I == 0 or W == 0)
    wire logic is_eqz = ((~|I) | (~|I));
    wire logic p_en = (P_EN | ~is_eqz);

    // mux_sel 
    // Mode 0: P = P_out + I * W
    // Mode 1: P = P_out + C
    wire logic opmode = mux_sel? 9'b010110000 : 9'b010000101;

    logic p_r1, p_r2;

    always @(posedge clk or negedge rst_n) begin
        if (rst_n) begin
            p_r1 <= 1'b0;
            p_r2 <= 1'b0;
        end
        else begin
            p_r1 <= is_eqz;
            p_r2 <= p_r1;
        end
    end
    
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

        .A(I),
        .B(W),
        .C(C),

        .OPMODE(opmode),
        .ALUMODE(4'b0000),      // Addition
        .INMODE(5'b00000),
        .CARRYINSEL(3'b000),
        .CARRYIN(1'b0),

        .CARRYCASCIN(1'b0),
        .MULTSIGNIN(1'b0),
        

        .CEA1(I_EN),
        .CEA2(I_EN),

        .CEB1(1'b0),
        .CEB2(W_EN),

        .CEALUMODE(1'b1),
        .CEINMODE(1'b1),

        .CEC(1'b1),
        .CECARRYIN(1'b0),
        .CECTRL(1'b1),
        .CED(1'b0),
        .CEM(1'b1),
        .CEP(p_en),

        .RSTA(rst_n),
        .RSTALLCARRYIN(rst_n),
        .RSTALUMODE(rst_n),
        .RSTB(rst_n),
        .RSTC(rst_n),
        .RSTCTRL(rst_n),
        .RSTD(rst_n),
        .RSTINMODE(rst_n),
        .RSTM(rst_n),
        .RSTP(rst_n),

        .P(P_out),
    );
    
endmodule