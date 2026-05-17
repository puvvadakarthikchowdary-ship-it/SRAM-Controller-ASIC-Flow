// ============================================================
// Project  : SRAM Memory Controller — RTL Design
// Author   : Puvvada Karthik Chowdary
// Tool     : ModelSim / OpenLane (SKY130 PDK)
// Description: Synchronous SRAM controller with read/write
//              operations, address decoding, and control signals
//              Implemented as part of RTL-to-GDSII ASIC flow
// ============================================================

module sram_controller #(
    parameter ADDR_WIDTH = 8,   // 256 locations
    parameter DATA_WIDTH = 8    // 8-bit data
)(
    input                    clk,
    input                    rst_n,    // Active-low reset
    input                    cs_n,     // Chip select (active low)
    input                    we_n,     // Write enable (active low)
    input                    oe_n,     // Output enable (active low)
    input  [ADDR_WIDTH-1:0]  addr,     // Address bus
    inout  [DATA_WIDTH-1:0]  data,     // Bidirectional data bus
    output reg               ready,   // Controller ready signal
    output reg               valid    // Data valid on read
);

    // Internal SRAM array (behavioral model)
    reg [DATA_WIDTH-1:0] sram_mem [0:(2**ADDR_WIDTH)-1];

    // Data bus control
    reg [DATA_WIDTH-1:0] data_out;
    reg                  data_oe;    // Output enable for data bus

    // Tristate data bus
    assign data = (data_oe) ? data_out : {DATA_WIDTH{1'bz}};

    // FSM States
    localparam IDLE  = 2'b00;
    localparam READ  = 2'b01;
    localparam WRITE = 2'b10;
    localparam DONE  = 2'b11;

    reg [1:0] state, next_state;

    // State register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next state logic
    always @(*) begin
        next_state = IDLE;
        case (state)
            IDLE: begin
                if (!cs_n && !we_n)       next_state = WRITE;
                else if (!cs_n && !oe_n)  next_state = READ;
                else                      next_state = IDLE;
            end
            WRITE: next_state = DONE;
            READ:  next_state = DONE;
            DONE:  next_state = IDLE;
        endcase
    end

    // Output logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ready   <= 1'b0;
            valid   <= 1'b0;
            data_oe <= 1'b0;
            data_out <= 0;
        end else begin
            ready   <= 1'b0;
            valid   <= 1'b0;
            data_oe <= 1'b0;

            case (state)
                IDLE: begin
                    ready <= 1'b1;
                end
                WRITE: begin
                    sram_mem[addr] <= data;  // Capture from bus
                    ready <= 1'b0;
                end
                READ: begin
                    data_out <= sram_mem[addr];
                    data_oe  <= 1'b1;
                    valid    <= 1'b1;
                end
                DONE: begin
                    ready   <= 1'b1;
                    data_oe <= 1'b0;
                end
            endcase
        end
    end

endmodule
