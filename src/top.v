module top(
    input clk,
    input reset,

    output [31:0] pc_out,
    output [31:0] reg3_out,
    output [31:0] reg4_out,
    output [31:0] reg5_out,
    output [31:0] data_mem0
);

    // GLOBAL / HAZARD & BRANCH SIGNALS
    wire hazard_stall;

    wire [31:0] id_ex_pc_plus4;
    wire [31:0] branch_target;

    wire id_ex_branch;
    wire branch_taken;

    wire jump_taken;
    wire [31:0] jump_target;


    // IF STAGE
    wire [31:0] pc_in;
    wire [31:0] pc_plus4;
    wire [31:0] instruction;

    pc pc_inst(
        .pc_in(pc_in),
        .pc_out(pc_out),
        .clk(clk),
        .reset(reset),

        .enable(~hazard_stall | branch_taken | jump)
    );

    pc_plus4 pc_plus4_inst(
        .pc(pc_out),
        .pc_plus4(pc_plus4)
    );

    instruction_memory im(
        .address(pc_out),
        .instruction(instruction)
    );


    
    // IF/ID PIPELINE REGISTER
    wire [31:0] if_id_pc_plus4;
    wire [31:0] if_id_instruction;

    if_id if_id_reg(
        .clk(clk),
        .reset(reset),

        .enable(~hazard_stall | branch_taken | jump),

        .flush(branch_taken | jump),

        .pc_plus4_in(pc_plus4),
        .instruction_in(instruction),

        .pc_plus4_out(if_id_pc_plus4),
        .instruction_out(if_id_instruction)
    );


    
    // ID STAGE
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] sign_ext_out;
    wire [4:0] write_reg;

    wire reg_dst;
    wire branch;
    wire mem_read;
    wire mem_to_reg;
    wire mem_write;
    wire alu_src;
    wire reg_write;
    wire jump;

    wire [1:0] alu_op;
    wire [3:0] alu_control;


    
    // Control Unit
    control_unit cu(
        .opcode(if_id_instruction[31:26]),
        .funct(if_id_instruction[5:0]),

        .reg_dst(reg_dst),
        .branch(branch),
        .mem_read(mem_read),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .jump(jump)
    );


    
    // Register File
    registers regs(
        .read_reg1(if_id_instruction[25:21]),
        .read_reg2(if_id_instruction[20:16]),

        .write_reg(mem_wb_dest_reg),
        .write_data(write_data),
        .reg_write(mem_wb_reg_write),

        .read_data1(read_data1),
        .read_data2(read_data2),

        .clk(clk),

        .reg3_out(reg3_out),
        .reg4_out(reg4_out),
        .reg5_out(reg5_out)
    );


    
    // Sign Extension
    sign_extend se(
        .in(if_id_instruction[15:0]),
        .out(sign_ext_out)
    );


    
    // Destination Register Selection
    mux2 #(.WIDTH(5)) mux_reg_dst(
        .in0(if_id_instruction[20:16]),
        .in1(if_id_instruction[15:11]),
        .sel(reg_dst),
        .out(write_reg)
    );


    
    // ID/EX PIPELINE REGISTER
    wire [31:0] id_ex_data1;
    wire [31:0] id_ex_data2;
    wire [31:0] id_ex_imm;

    wire [5:0] id_ex_funct;

    wire [4:0] id_ex_dest_reg;
    wire [4:0] id_ex_rs;
    wire [4:0] id_ex_rt;

    wire [1:0] id_ex_alu_op;

    wire id_ex_alu_src;
    wire id_ex_mem_read;
    wire id_ex_mem_write;
    wire id_ex_mem_to_reg;
    wire id_ex_reg_write;

    hazard_detection_unit hdu(
        .opcode(if_id_instruction[31:26]),

        .if_id_rs(if_id_instruction[25:21]),
        .if_id_rt(if_id_instruction[20:16]),

        .id_ex_rt(id_ex_rt),
        .id_ex_mem_read(id_ex_mem_read),

        .stall(hazard_stall)
    );


    id_ex id_ex_reg(
        .clk(clk),
        .reset(reset),

        .flush(branch_taken),

        .data1_in(read_data1),
        .data2_in(read_data2),
        .imm_in(sign_ext_out),
        .pc_plus4_in(if_id_pc_plus4),

        .funct_code_in(if_id_instruction[5:0]),

        .dest_reg_in(hazard_stall ? 5'b00000 : write_reg),

        .rs_in(if_id_instruction[25:21]),
        .rt_in(if_id_instruction[20:16]),

        .alu_op_in(hazard_stall ? 2'b00 : alu_op),

        .alu_src_in(hazard_stall ? 1'b0 : alu_src),
        .mem_read_in(hazard_stall ? 1'b0 : mem_read),
        .mem_write_in(hazard_stall ? 1'b0 : mem_write),
        .mem_to_reg_in(hazard_stall ? 1'b0 : mem_to_reg),
        .reg_write_in(hazard_stall ? 1'b0 : reg_write),

        .branch_in(hazard_stall ? 1'b0 : branch),

        .data1_out(id_ex_data1),
        .data2_out(id_ex_data2),
        .imm_out(id_ex_imm),
        .pc_plus4_out(id_ex_pc_plus4),

        .funct_code_out(id_ex_funct),

        .dest_reg_out(id_ex_dest_reg),
        .rs_out(id_ex_rs),
        .rt_out(id_ex_rt),

        .alu_op_out(id_ex_alu_op),

        .alu_src_out(id_ex_alu_src),
        .mem_read_out(id_ex_mem_read),
        .mem_write_out(id_ex_mem_write),
        .mem_to_reg_out(id_ex_mem_to_reg),
        .reg_write_out(id_ex_reg_write),

        .branch_out(id_ex_branch)
    );


    
    // EX STAGE
    wire [3:0] ex_alu_control;

    wire [31:0] ex_alu_b;
    wire [31:0] ex_alu_result;

    wire ex_zero;


    
    // FORWARDING UNIT
    wire [1:0] forward_a;
    wire [1:0] forward_b;

    wire [31:0] forwarded_data1;
    wire [31:0] forwarded_data2;


    forwarding_unit fu(
        .id_ex_rs(id_ex_rs),
        .id_ex_rt(id_ex_rt),

        .ex_mem_dest_reg(ex_mem_dest_reg),
        .ex_mem_reg_write(ex_mem_reg_write),

        .mem_wb_dest_reg(mem_wb_dest_reg),
        .mem_wb_reg_write(mem_wb_reg_write),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );


    
    // Forwarding MUX - ALU Source A
    mux3 mux_forward_a(
        .in0(id_ex_data1),
        .in1(write_data),
        .in2(ex_mem_alu_result),

        .sel(forward_a),

        .out(forwarded_data1)
    );


    
    // Forwarding MUX - ALU Source B
    mux3 mux_forward_b(
        .in0(id_ex_data2),
        .in1(write_data),
        .in2(ex_mem_alu_result),

        .sel(forward_b),

        .out(forwarded_data2)
    );


    
    // ALU Control
    alu_control ac(
        .alu_op(id_ex_alu_op),
        .funct(id_ex_funct),
        .alu_control(ex_alu_control)
    );


    
    // ALU Source MUX
    mux2 mux_alu_src(
        .in0(forwarded_data2),
        .in1(id_ex_imm),

        .sel(id_ex_alu_src),

        .out(ex_alu_b)
    );


    
    // ALU
    alu alu_inst(
        .a(forwarded_data1),
        .b(ex_alu_b),

        .alu_control(ex_alu_control),

        .result(ex_alu_result),
        .zero(ex_zero)
    );

    // Branch target calculation
    branch_target_adder bta(
        .pc_plus4(id_ex_pc_plus4),
        .sign_ext(id_ex_imm),

        .branch_target(branch_target)
    );

    // Branch decision
    assign branch_taken = id_ex_branch && ex_zero;


    
    // EX/MEM PIPELINE REGISTER
    wire [31:0] ex_mem_alu_result;
    wire [31:0] ex_mem_data2;

    wire [4:0] ex_mem_dest_reg;

    wire ex_mem_zero;
    wire ex_mem_mem_read;
    wire ex_mem_mem_write;
    wire ex_mem_mem_to_reg;
    wire ex_mem_reg_write;


    ex_mem ex_mem_reg(
        .clk(clk),
        .reset(reset),

        .alu_res_in(ex_alu_result),
        .data2_in(forwarded_data2),
        .dest_reg_in(id_ex_dest_reg),

        .zero_in(ex_zero),
        .mem_read_in(id_ex_mem_read),
        .mem_write_in(id_ex_mem_write),
        .mem_to_reg_in(id_ex_mem_to_reg),
        .reg_write_in(id_ex_reg_write),

        .alu_res_out(ex_mem_alu_result),
        .data2_out(ex_mem_data2),
        .dest_reg_out(ex_mem_dest_reg),

        .zero_out(ex_mem_zero),
        .mem_read_out(ex_mem_mem_read),
        .mem_write_out(ex_mem_mem_write),
        .mem_to_reg_out(ex_mem_mem_to_reg),
        .reg_write_out(ex_mem_reg_write)
    );


    
    // MEM STAGE
    wire [31:0] mem_read_data;


    data_memory dm(
        .address(ex_mem_alu_result),
        .write_data(ex_mem_data2),

        .mem_read(ex_mem_mem_read),
        .mem_write(ex_mem_mem_write),

        .read_data(mem_read_data),

        .clk(clk)
    );


    assign data_mem0 = dm.mem[0];


    
    // MEM/WB PIPELINE REGISTER
    wire [31:0] mem_wb_alu_result;
    wire [31:0] mem_wb_read_data;

    wire [4:0] mem_wb_dest_reg;

    wire mem_wb_mem_to_reg;
    wire mem_wb_reg_write;


    mem_wb mem_wb_reg(
        .clk(clk),
        .reset(reset),

        .alu_res_in(ex_mem_alu_result),
        .read_data_in(mem_read_data),

        .dest_reg_in(ex_mem_dest_reg),

        .mem_to_reg_in(ex_mem_mem_to_reg),
        .reg_write_in(ex_mem_reg_write),

        .alu_res_out(mem_wb_alu_result),
        .read_data_out(mem_wb_read_data),

        .dest_reg_out(mem_wb_dest_reg),

        .mem_to_reg_out(mem_wb_mem_to_reg),
        .reg_write_out(mem_wb_reg_write)
    );


    
    // WB STAGE
    wire [31:0] write_data;


    mux2 mux_mem_to_reg(
        .in0(mem_wb_alu_result),
        .in1(mem_wb_read_data),

        .sel(mem_wb_mem_to_reg),

        .out(write_data)
    );


    
    // JUMP & PC UPDATE
    

    // Jump target calculation
    assign jump_target = {
        if_id_pc_plus4[31:28],
        if_id_instruction[25:0],
        2'b00
    };

    // Jump is decoded in ID
    assign jump_taken = jump && !branch_taken;

    // PC selection
    assign pc_in =
        branch_taken ? branch_target :
        jump_taken   ? jump_target   :
                       pc_plus4;

endmodule