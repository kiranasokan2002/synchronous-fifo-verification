// ============================================================
// Testbench   : fifo_tb
// Description : Task-based behavioral testbench for the
//               8-bit x 16-word Synchronous FIFO.
//               Covers reset, single write/read, full-buffer
//               write, and full-buffer read scenarios.
// ============================================================
`timescale 1ns/1ps

module fifo_tb;

    // Parameters
    parameter WIDTH = 8;
    parameter DEPTH = 16;

    // Inputs
    reg clk;
    reg rst_n;
    reg wr;
    reg rd;
    reg [WIDTH-1:0] data_in;

    // Outputs
    wire fifo_full;
    wire fifo_empty;
    wire [WIDTH-1:0] data_out;

    // Instantiate the Unit Under Test (UUT)
    fifo uut (
        .clk(clk),
        .rst_n(rst_n),
        .wr(wr),
        .rd(rd),
        .data_in(data_in),
        .data_out(data_out),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty)
    );

    // Clock Generation
    always #5 clk = ~clk;

    // --- WRITE TASK ---
    task write_fifo(input [WIDTH-1:0] value);
        begin
            @(negedge clk);
            if (!fifo_full) begin
                wr = 1;
                data_in = value;
                $display("[WRITE] Data: %h", value);
            end
            @(negedge clk);
            wr = 0;
        end
    endtask

    // --- READ TASK ---
    task read_fifo();
        begin
            @(negedge clk);
            if (!fifo_empty) begin
                rd = 1;
            end
            @(negedge clk);
            $display("[READ]  Data: %h", data_out);
            rd = 0;
        end
    endtask

    // Initial Block - Stimulus
    initial begin
        // Initialize Inputs
        clk = 0;
        rst_n = 0;
        wr = 0;
        rd = 0;
        data_in = 0;

        // Reset the system
        #20 rst_n = 1;
        $display("--- Reset Released ---");

        // Test Case 1: Write and Read a single value
        write_fifo(8'hAA);
        read_fifo();

        // Test Case 2: Fill the FIFO
        $display("--- Filling FIFO ---");
        repeat (16) begin
            write_fifo($random % 256);
        end

        // Test Case 3: Read back all values
        $display("--- Emptying FIFO ---");
        repeat (16) begin
            read_fifo();
        end

        #50;
        $display("Verification Complete.");
        $stop;
    end

endmodule
