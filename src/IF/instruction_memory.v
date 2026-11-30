
module instruction_memory(

    input [31:0] address,
    output [31:0] instruction

);

    reg [31:0] instruction_memory [0:1023];

    integer i;

    assign instruction = instruction_memory[address[11:2]];

    initial begin

        // Initialize instruction memory with NOPs
        for (i = 0; i < 1024; i = i + 1) begin
            instruction_memory[i] = 32'h00000000;
        end

        // ARITHMETIC AND FORWARDING
        instruction_memory[0] = 32'h2003000A; // addi $3,$0,10
        instruction_memory[1] = 32'h20040014; // addi $4,$0,20
        instruction_memory[2] = 32'h00642820; // add  $5,$3,$4 = 30
        instruction_memory[3] = 32'h00A33020; // add  $6,$5,$3 = 40
        instruction_memory[4] = 32'h00C53820; // add  $7,$6,$5 = 70

        // STORE, LOAD AND LOAD-USE HAZARD
        instruction_memory[5] = 32'hAC050000; // sw $5,0($0)
        instruction_memory[6] = 32'h8C080000; // lw $8,0($0)
        instruction_memory[7] = 32'h01034820; // add $9,$8,$3 = 40

        // TAKEN BRANCH
        instruction_memory[8]  = 32'h200A0028; // addi $10,$0,40
        instruction_memory[9]  = 32'h112A0002; // beq $9,$10,2
        instruction_memory[10] = 32'h20050063; // Wrong path
        instruction_memory[11] = 32'h20050062; // Wrong path
        instruction_memory[12] = 32'h2005002A; // Target: addi $5,$0,42

        // NOT-TAKEN BRANCH
        instruction_memory[13] = 32'h10640002; // beq $3,$4,2
        instruction_memory[14] = 32'h2005004D; // addi $5,$0,77
        instruction_memory[15] = 32'h20050058; // addi $5,$0,88

        // LOGICAL OPERATIONS
        instruction_memory[16] = 32'h00645824; // and $11,$3,$4
        instruction_memory[17] = 32'h00646025; // or  $12,$3,$4
        instruction_memory[18] = 32'h0064682A; // slt $13,$3,$4

        // JUMP
        instruction_memory[19] = 32'h08000016; // j 22
        instruction_memory[20] = 32'h20050042; // Wrong path
        instruction_memory[21] = 32'h20050043; // Wrong path
        instruction_memory[22] = 32'h20050063; // Target: addi $5,$0,99

    end

endmodule
