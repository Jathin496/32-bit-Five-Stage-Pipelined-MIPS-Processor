module mem_wb(
    input clk, reset,
    input [31:0] alu_res_in, read_data_in,
    input [4:0] dest_reg_in,
    input mem_to_reg_in, reg_write_in,
    output reg [31:0] alu_res_out, read_data_out,
    output reg [4:0] dest_reg_out,
    output reg mem_to_reg_out, reg_write_out
);

always@(posedge clk) begin
    if(reset) begin
        alu_res_out <= 32'b0;
        read_data_out <= 32'b0;
        dest_reg_out <= 5'b0;
        mem_to_reg_out <= 1'b0;
        reg_write_out <= 1'b0;
    end
    else begin
        alu_res_out <= alu_res_in;
        read_data_out <= read_data_in;
        dest_reg_out <= dest_reg_in;
        mem_to_reg_out <= mem_to_reg_in;
        reg_write_out <= reg_write_in;
    end
end
endmodule