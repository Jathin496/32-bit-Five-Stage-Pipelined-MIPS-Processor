module branch_target_adder(
    input [31:0] pc_plus4,
    input [31:0] sign_ext,
    output [31:0] branch_target
);

    assign branch_target = pc_plus4 + (sign_ext << 2);

endmodule