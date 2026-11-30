module registers(
    input [4:0] read_reg1,
    input [4:0] read_reg2,

    input [4:0] write_reg,
    input [31:0] write_data,
    input reg_write,

    output [31:0] read_data1,
    output [31:0] read_data2,

    output [31:0] reg3_out,
    output [31:0] reg4_out,
    output [31:0] reg5_out,

    input clk
);

    reg [31:0] reg_file [0:31];

    integer i;

    // Initialize registers
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            reg_file[i] = 32'b0;
        end
    end


    // Register reads

    // Write-through behavior:
    // If a register is being written in WB while it is also being read in ID, give the new value directly.

    assign read_data1 =
        (reg_write && (write_reg != 0) && (write_reg == read_reg1))
        ? write_data
        : reg_file[read_reg1];

    assign read_data2 =
        (reg_write && (write_reg != 0) && (write_reg == read_reg2))
        ? write_data
        : reg_file[read_reg2];


    // Debug outputs
    assign reg3_out = reg_file[3];
    assign reg4_out = reg_file[4];
    assign reg5_out = reg_file[5];


    // Register write
    always @(posedge clk) begin

        if (reg_write && write_reg != 0) begin
            reg_file[write_reg] <= write_data;
        end

        // $zero is always zero
        reg_file[0] <= 32'b0;

    end

endmodule