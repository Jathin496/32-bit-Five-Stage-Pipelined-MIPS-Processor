module forwarding_unit(
    input  [4:0] id_ex_rs,
    input  [4:0] id_ex_rt,

    input  [4:0] ex_mem_dest_reg,
    input        ex_mem_reg_write,

    input  [4:0] mem_wb_dest_reg,
    input        mem_wb_reg_write,

    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);

    always @(*) begin

        // Default: no forwarding
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forwarding for ALU Source A

        // Forward from EX/MEM
        if (ex_mem_reg_write &&
            (ex_mem_dest_reg != 5'b00000) &&
            (ex_mem_dest_reg == id_ex_rs)) begin

            forward_a = 2'b10;

        end

        // Forward from MEM/WB
        else if (mem_wb_reg_write &&
                 (mem_wb_dest_reg != 5'b00000) &&
                 (mem_wb_dest_reg == id_ex_rs)) begin

            forward_a = 2'b01;

        end


        // Forwarding for ALU Source B

        // Forward from EX/MEM
        if (ex_mem_reg_write &&
            (ex_mem_dest_reg != 5'b00000) &&
            (ex_mem_dest_reg == id_ex_rt)) begin

            forward_b = 2'b10;

        end

        // Forward from MEM/WB
        else if (mem_wb_reg_write &&
                 (mem_wb_dest_reg != 5'b00000) &&
                 (mem_wb_dest_reg == id_ex_rt)) begin

            forward_b = 2'b01;

        end

    end

endmodule