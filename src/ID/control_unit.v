module control_unit(
    input [5:0] opcode,
    input [5:0] funct,
    output reg reg_dst,
    output reg branch,
    output reg mem_read,
    output reg mem_to_reg,
    output reg [1:0] alu_op,
    output reg mem_write,
    output reg alu_src,
    output reg reg_write,
    output reg jump
);

    always @(*) begin
        case (opcode)
            6'b000000: begin // R-type
                reg_dst = 1;
                branch = 0;
                mem_read = 0;
                mem_to_reg = 0;
                alu_op = 2'b10;
                mem_write = 0;
                alu_src = 0;
                reg_write = 1;
                jump = 0;
            end
            6'b100011: begin // lw
                reg_dst = 0;
                branch = 0;
                mem_read = 1;
                mem_to_reg = 1;
                alu_op = 2'b00;
                mem_write = 0;
                alu_src = 1;
                reg_write = 1;
                jump = 0;
            end
            6'b101011: begin // sw
                reg_dst = 0; // Don't care
                branch = 0;
                mem_read = 0;
                mem_to_reg = 0; // Don't care
                alu_op = 2'b00;
                mem_write = 1;
                alu_src = 1;
                reg_write = 0;
                jump = 0;
            end
            6'b000100: begin // beq
                reg_dst = 0; // Don't care
                branch = 1;
                mem_read = 0;
                mem_to_reg = 0; // Don't care
                alu_op = 2'b01;
                mem_write = 0;
                alu_src = 0;
                reg_write = 0;
                jump = 0;
            end
            6'b000010: begin // j
                reg_dst = 0; // Don't care
                branch = 0;
                mem_read = 0;
                mem_to_reg = 0; // Don't care
                alu_op = 2'b00; // Don't care
                mem_write = 0;
                alu_src = 0; // Don't care
                reg_write = 0;
                jump = 1;
            end
            6'b001000: begin // addi
                reg_dst = 0;
                branch = 0;
                mem_read = 0;
                mem_to_reg = 0;
                alu_op = 2'b00;
                mem_write = 0;
                alu_src = 1;
                reg_write = 1;
                jump = 0;
            end
            default: begin
                reg_dst = 0;
                branch = 0;
                mem_read = 0;
                mem_to_reg = 0;
                alu_op = 2'b00;
                mem_write = 0;
                alu_src = 0;
                reg_write = 0;
                jump = 0;
            end
        endcase
    end

endmodule