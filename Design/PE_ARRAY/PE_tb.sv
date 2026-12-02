module PE_tb ();
    bit clk;

    logic rst_n;
    logic [7:0] I;
    logic [7:0] W;
    logic I_EN, W_EN;
    logic mux_sel;
    logic [31:0] C;
    logic P_EN;
    logic [31:0] P_dut;
    logic [31:0] P_expected;

    // clock generation
    always #5 clk = ~clk;

    PE pe_inst (
        .clk(clk), 
        .rst_n(rst_n),
        .I(I), 
        .W(W),
        .I_EN(I_EN), 
        .W_EN(W_EN),
        .mux_sel(mux_sel),
        .C(C),
        .P_EN(P_EN),
        .P_out(P_dut)
    );

    initial begin
        rst_n = 1;

    end

    task PE_goldenModel();
        
    endtask

    task check_output();
        @();

        if (P_dut === P_expected) 
    endtask

endmodule