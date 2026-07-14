// ============================================================
// Module      : fifo
// Description : 8-bit wide, 16-word deep Synchronous FIFO
//               Single clock domain for both read and write.
// ============================================================
module fifo (
    input clk,
    input rst_n,
    input wr,
    input rd,
    input [7:0] data_in,
    output [7:0] data_out,
    output fifo_full,
    output fifo_empty
);

    parameter FIFO_WIDTH = 8;
    parameter FIFO_DEPTH = 16;

    reg [FIFO_WIDTH-1:0] data_out_reg;
    reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];   // Memory array (16 x 8-bit)

    reg [3:0] wr_ptr;          // Write pointer
    reg [3:0] rd_ptr;          // Read pointer
    reg [3:0] wr_rd_ptr_diff;  // Tracks current fill level of FIFO

    integer i;

    // Connect internal register to output port
    assign data_out = data_out_reg;

    // FIFO Status Logic
    // Empty: pointers match and fill level is zero
    // Full : fill level has reached the defined threshold (14)
    assign fifo_full  = (wr_ptr == 4'd0 && wr_rd_ptr_diff == 4'd14) ? 1'b1 : 1'b0;
    assign fifo_empty = (rd_ptr == 4'd0 && wr_rd_ptr_diff == 4'd0)  ? 1'b1 : 1'b0;

    // Memory Write & Reset
    always @ (posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < FIFO_DEPTH; i = i + 1)
                mem[i] <= 8'd0;
        end
        else if (wr) begin
            mem[wr_ptr] <= data_in;
        end
    end

    // Write Pointer
    always @ (posedge clk or negedge rst_n) begin
        if (!rst_n)
            wr_ptr <= 4'd0;
        else if (wr)
            wr_ptr <= wr_ptr + 4'd1;
    end

    // Read Operation
    always @ (posedge clk or negedge rst_n) begin
        if (!rst_n)
            data_out_reg <= 8'd0;
        else if (rd)
            data_out_reg <= mem[rd_ptr];
    end

    // Read Pointer
    always @ (posedge clk or negedge rst_n) begin
        if (!rst_n)
            rd_ptr <= 4'd0;
        else if (rd)
            rd_ptr <= rd_ptr + 4'd1;
    end

    // Pointer Difference Logic (tracks fill level for full/empty flags)
    always @ (posedge clk or negedge rst_n) begin
        if (!rst_n)
            wr_rd_ptr_diff <= 4'd0;
        else if (wr && !rd && wr_rd_ptr_diff != 4'd15)
            wr_rd_ptr_diff <= wr_rd_ptr_diff + 4'd1;
        else if (rd && !wr && wr_rd_ptr_diff != 4'd0)
            wr_rd_ptr_diff <= wr_rd_ptr_diff - 4'd1;
    end

endmodule
