
module BRAM_WRAPPER #(
    parameter ADDR_WIDTH  = 10,                                 // Address width
    parameter DATA_WIDTH  = 8,                                  // Data width

    localparam MEMORY_SIZE = (2**ADDR_WIDTH) * DATA_WIDTH       // Total memory capacity in bits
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
    output wire logic [DATA_WIDTH-1:0] dout
);

    xpm_memory_spram #(

        // Memory configuration
        .ADDR_WIDTH_A       (ADDR_WIDTH),                       // Address width
        .MEMORY_SIZE        (MEMORY_SIZE),                      // Total memory size
        .MEMORY_PRIMITIVE   ("block"),                          // Block RAM

        // Data width configuration
        .READ_DATA_WIDTH_A  (DATA_WIDTH),                       // Read data width
        .WRITE_DATA_WIDTH_A (DATA_WIDTH),                       // Write data width
        .BYTE_WRITE_WIDTH_A (DATA_WIDTH),                       // Write enable granularity

        // Read configuration
        .READ_LATENCY_A     (1),                                // Read latency
        .WRITE_MODE_A       ("read_first"),                     // Old data on read/write collision

        // ECC configuration
        .ECC_MODE           ("no_ecc"),                         // Disable ECC

        // Power management
        .AUTO_SLEEP_TIME    (0),                                // Disable auto sleep
        .WAKEUP_TIME        ("disable_sleep"),                  // Disable sleep support

        // Initialization configuration
        .MEMORY_INIT_FILE   ("none"),                           // No initialization file
        .MEMORY_INIT_PARAM  ("0"),                              // Initialization value
        .USE_MEM_INIT       (0),                                // Disable memory initialization
        .USE_MEM_INIT_MMI   (0),                                // Disable MMI initialization

        // Reset configuration
        .RST_MODE_A         ("SYNC"),                           // Synchronous reset
        .READ_RESET_VALUE_A ("0"),                              // Reset output value

        // BRAM configuration
        .CASCADE_HEIGHT     (0),                                // Automatic cascade height
        .MESSAGE_CONTROL    (0),                                // Disable messages
        .SIM_ASSERT_CHK     (1)                                 // Enable simulation checks

    ) bram_inst (
        .clka  (clk),                                           // Port A clock

        .ena   (en),                                            // Port A enable
        .wea   (we),                                            // Write enable
        .addra (addr),                                          // Read/write address

        .dina  (din),                                           // Write data
        .douta (dout),                                          // Read data

        .regcea (1'b1),                                         // Output register enable
        .rsta   (~rst_n),                                       // Active-high reset

        .sleep  (1'b0),                                         // Sleep control

        .injectsbiterra (1'b0),                                 // Single-bit error injection
        .injectdbiterra (1'b0)                                  // Double-bit error injection
    );

endmodule