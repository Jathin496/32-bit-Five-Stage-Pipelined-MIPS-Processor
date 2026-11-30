module ex_mem(
    input clk, reset,
    input [31:0] alu_res_in, data2_in,
    input [4:0] dest_reg_in,
    input zero_in, mem_read_in, mem_write_in, mem_to_reg_in, reg_write_in,
    output reg [31:0] alu_res_out, data2_out,
    output reg [4:0] dest_reg_out,
    output reg zero_out, mem_read_out, mem_write_out, mem_to_reg_out, reg_write_out
);

always@(posedge clk) begin
    if(reset) begin
        alu_res_out <= 32'b0;
        data2_out <= 32'b0;
        dest_reg_out <= 5'b0;
        zero_out <= 1'b0;
        mem_read_out <= 1'b0;
        mem_write_out <= 1'b0;
        mem_to_reg_out <= 1'b0;
        reg_write_out <= 1'b0;
    end
    else begin
        alu_res_out <= alu_res_in;
        data2_out <= data2_in;
        dest_reg_out <= dest_reg_in;
        zero_out <= zero_in;
        mem_read_out <= mem_read_in;
        mem_write_out <= mem_write_in;
        mem_to_reg_out <= mem_to_reg_in;
        reg_write_out <= reg_write_in;
    end
end
endmodule