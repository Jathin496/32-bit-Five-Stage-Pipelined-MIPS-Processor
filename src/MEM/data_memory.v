module data_memory(
    input [31:0] address,
    input [31:0] write_data,
    input mem_read,
    input mem_write,
    input clk,
    output reg [31:0] read_data
);

    reg [31:0] mem [0:255];

    always @(*) begin
        if (mem_read) begin
            read_data = mem[address[7:0]];
        end else begin
            read_data = 32'b0;
        end
    end

    always @(posedge clk) begin
        if (mem_write) begin
            mem[address[7:0]] <= write_data;
        end
    end

endmodule