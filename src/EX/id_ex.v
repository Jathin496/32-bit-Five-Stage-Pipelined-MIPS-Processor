
module id_ex(

    input clk,
    input reset,
    input flush,

    input [31:0] data1_in,
    input [31:0] data2_in,
    input [31:0] imm_in,
    input [31:0] pc_plus4_in,

    input [5:0] funct_code_in,

    input [4:0] dest_reg_in,
    input [4:0] rs_in,
    input [4:0] rt_in,

    input [1:0] alu_op_in,

    input alu_src_in,
    input mem_read_in,
    input mem_write_in,
    input mem_to_reg_in,
    input reg_write_in,
    input branch_in,

    output reg [31:0] data1_out,
    output reg [31:0] data2_out,
    output reg [31:0] imm_out,
    output reg [31:0] pc_plus4_out,

    output reg [5:0] funct_code_out,

    output reg [4:0] dest_reg_out,
    output reg [4:0] rs_out,
    output reg [4:0] rt_out,

    output reg [1:0] alu_op_out,

    output reg alu_src_out,
    output reg mem_read_out,
    output reg mem_write_out,
    output reg mem_to_reg_out,
    output reg reg_write_out,
    output reg branch_out

);

    always @(posedge clk) begin

        if (reset || flush) begin

            data1_out <= 32'b0;
            data2_out <= 32'b0;
            imm_out <= 32'b0;
            pc_plus4_out <= 32'b0;

            funct_code_out <= 6'b0;

            dest_reg_out <= 5'b0;
            rs_out <= 5'b0;
            rt_out <= 5'b0;

            alu_op_out <= 2'b0;

            alu_src_out <= 1'b0;
            mem_read_out <= 1'b0;
            mem_write_out <= 1'b0;
            mem_to_reg_out <= 1'b0;
            reg_write_out <= 1'b0;
            branch_out <= 1'b0;

        end

        else begin

            data1_out <= data1_in;
            data2_out <= data2_in;
            imm_out <= imm_in;
            pc_plus4_out <= pc_plus4_in;

            funct_code_out <= funct_code_in;

            dest_reg_out <= dest_reg_in;
            rs_out <= rs_in;
            rt_out <= rt_in;

            alu_op_out <= alu_op_in;

            alu_src_out <= alu_src_in;
            mem_read_out <= mem_read_in;
            mem_write_out <= mem_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out <= reg_write_in;
            branch_out <= branch_in;

        end

    end

endmodule
