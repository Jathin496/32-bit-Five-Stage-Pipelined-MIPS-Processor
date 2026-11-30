
`timescale 1ns/1ps

module top_tb;

    reg clk;
    reg reset;

    wire [31:0] pc_out;
    wire [31:0] reg3_out;
    wire [31:0] reg4_out;
    wire [31:0] reg5_out;
    wire [31:0] data_mem0;

    top uut(
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out),
        .reg3_out(reg3_out),
        .reg4_out(reg4_out),
        .reg5_out(reg5_out),
        .data_mem0(data_mem0)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Simulation
    initial begin

        clk = 0;
        reset = 1;

        $dumpfile("waveform.vcd");
        $dumpvars(0, top_tb);

        #10;
        reset = 0;

        // Allow the program to finish
        #400;

        $display("\n====================================");
        $display("       FINAL MIPS PROCESSOR TEST");
        $display("====================================");

        // Register checks
        $display("\n--- Register Values ---");

        $display("$3  = %d", reg3_out);
        $display("$4  = %d", reg4_out);
        $display("$5  = %d", reg5_out);

        // Internal register checks
        $display("\n--- Internal Register Checks ---");

        $display("$6  = %d", uut.regs.reg_file[6]);
        $display("$7  = %d", uut.regs.reg_file[7]);
        $display("$8  = %d", uut.regs.reg_file[8]);
        $display("$9  = %d", uut.regs.reg_file[9]);
        $display("$10 = %d", uut.regs.reg_file[10]);
        $display("$11 = %d", uut.regs.reg_file[11]);
        $display("$12 = %d", uut.regs.reg_file[12]);
        $display("$13 = %d", uut.regs.reg_file[13]);

        // Memory check
        $display("\n--- Memory Check ---");
        $display("Memory[0] = %d", data_mem0);

        // Final verification
        if (
            reg3_out == 10 &&
            reg4_out == 20 &&
            reg5_out == 99 &&
            data_mem0 == 30 &&

            uut.regs.reg_file[6] == 40 &&
            uut.regs.reg_file[7] == 70 &&
            uut.regs.reg_file[8] == 30 &&
            uut.regs.reg_file[9] == 40 &&
            uut.regs.reg_file[10] == 40 &&
            uut.regs.reg_file[11] == 0 &&
            uut.regs.reg_file[12] == 30 &&
            uut.regs.reg_file[13] == 1
        ) 

            $display("\nOVERALL RESULT: PASS");

        else begin

            $display("\nOVERALL RESULT: FAIL");

        end

        $display("====================================\n");

        $finish;

    end

    // Debug output
    always @(posedge clk) begin

        #1;

        $display(
            "T=%0t PC=%h IF_ID=%h BRANCH=%b JUMP=%b STALL=%b",
            $time,
            pc_out,
            uut.if_id_instruction,
            uut.branch_taken,
            uut.jump_taken,
            uut.hazard_stall
        );

    end

endmodule