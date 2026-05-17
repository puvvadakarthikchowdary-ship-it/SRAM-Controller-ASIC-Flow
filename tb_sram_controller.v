// ============================================================
// Testbench : SRAM Memory Controller Verification
// Author    : Puvvada Karthik Chowdary
// Tool      : ModelSim / GTKWave
// ============================================================

`timescale 1ns/1ps

module tb_sram_controller;

    parameter ADDR_WIDTH = 8;
    parameter DATA_WIDTH = 8;

    reg                   clk, rst_n;
    reg                   cs_n, we_n, oe_n;
    reg  [ADDR_WIDTH-1:0] addr;
    wire [DATA_WIDTH-1:0] data;
    wire                  ready, valid;

    reg [DATA_WIDTH-1:0]  data_drive;
    reg                   data_drive_en;

    assign data = data_drive_en ? data_drive : {DATA_WIDTH{1'bz}};

    sram_controller #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .cs_n(cs_n), .we_n(we_n), .oe_n(oe_n),
        .addr(addr), .data(data),
        .ready(ready), .valid(valid)
    );

    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    // Write task
    task sram_write;
        input [ADDR_WIDTH-1:0] a;
        input [DATA_WIDTH-1:0] d;
        begin
            @(posedge clk); #1;
            addr = a; data_drive = d; data_drive_en = 1;
            cs_n = 0; we_n = 0; oe_n = 1;
            @(posedge clk); #1;
            cs_n = 1; we_n = 1; data_drive_en = 0;
            @(posedge clk); #1;
        end
    endtask

    // Read task
    task sram_read;
        input [ADDR_WIDTH-1:0] a;
        input [DATA_WIDTH-1:0] expected;
        begin
            @(posedge clk); #1;
            addr = a; data_drive_en = 0;
            cs_n = 0; we_n = 1; oe_n = 0;
            @(posedge clk); #1;
            @(posedge clk); #1;
            if (data === expected) begin
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: addr=%0h exp=%0h got=%0h", a, expected, data);
                fail_count = fail_count + 1;
            end
            cs_n = 1; oe_n = 1;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $dumpfile("sram_controller.vcd");
        $dumpvars(0, tb_sram_controller);
        clk = 0; rst_n = 0;
        cs_n = 1; we_n = 1; oe_n = 1;
        data_drive_en = 0; data_drive = 0;
        addr = 0;

        // Reset
        repeat(3) @(posedge clk); #1 rst_n = 1;

        $display("=== TC1: Single write and read ===");
        sram_write(8'h10, 8'hAB);
        sram_read(8'h10, 8'hAB);

        $display("=== TC2: Sequential write 16 locations ===");
        for (i = 0; i < 16; i = i + 1)
            sram_write(i, i * 2);

        $display("=== TC3: Sequential read verify ===");
        for (i = 0; i < 16; i = i + 1)
            sram_read(i, i * 2);

        $display("=== TC4: Overwrite same address ===");
        sram_write(8'h05, 8'hFF);
        sram_read(8'h05, 8'hFF);

        $display("=== TC5: Boundary addresses ===");
        sram_write(8'h00, 8'hAA);
        sram_write(8'hFF, 8'h55);
        sram_read(8'h00, 8'hAA);
        sram_read(8'hFF, 8'h55);

        $display("=== TC6: Data patterns ===");
        sram_write(8'h20, 8'hFF); sram_read(8'h20, 8'hFF);
        sram_write(8'h21, 8'h00); sram_read(8'h21, 8'h00);
        sram_write(8'h22, 8'hAA); sram_read(8'h22, 8'hAA);
        sram_write(8'h23, 8'h55); sram_read(8'h23, 8'h55);

        $display("=== TC7: Reset mid-operation ===");
        sram_write(8'h30, 8'hBB);
        rst_n = 0;
        repeat(2) @(posedge clk); #1 rst_n = 1;
        repeat(2) @(posedge clk); #1;
        if (ready === 1'b1) begin
            $display("PASS: Controller ready after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: Controller not ready after reset");
            fail_count = fail_count + 1;
        end

        #20;
        $display("====================================");
        $display("PASS: %0d | FAIL: %0d | TOTAL: %0d",
                  pass_count, fail_count, pass_count + fail_count);
        $display("====================================");
        $finish;
    end

endmodule
