
module hazard_detection_unit(

    input [5:0] opcode,

    input [4:0] if_id_rs,
    input [4:0] if_id_rt,

    input [4:0] id_ex_rt,
    input       id_ex_mem_read,

    output reg  stall

);

    reg uses_rs;
    reg uses_rt;

    always @(*) begin

        // Determine which source registers
        // the instruction in IF/ID actually uses.

        uses_rs = 1'b0;
        uses_rt = 1'b0;

        case (opcode)

            6'b000000: begin
                // R-type: add, sub, and, or, slt
                uses_rs = 1'b1;
                uses_rt = 1'b1;
            end

            6'b100011: begin
                // lw: base register only
                uses_rs = 1'b1;
            end

            6'b101011: begin
                // sw: base and data registers
                uses_rs = 1'b1;
                uses_rt = 1'b1;
            end

            6'b000100: begin
                // beq: both source registers
                uses_rs = 1'b1;
                uses_rt = 1'b1;
            end

            6'b001000: begin
                // addi: source register only
                uses_rs = 1'b1;
            end

            6'b000010: begin
                // j: no source registers
                uses_rs = 1'b0;
                uses_rt = 1'b0;
            end

            default: begin
                uses_rs = 1'b0;
                uses_rt = 1'b0;
            end

        endcase

        // Default: no hazard
        stall = 1'b0;

        // Load-use hazard detection
        if (id_ex_mem_read &&
            (id_ex_rt != 5'b00000) &&
            (
                (uses_rs && (if_id_rs == id_ex_rt)) ||
                (uses_rt && (if_id_rt == id_ex_rt))
            )
        ) begin

            stall = 1'b1;

        end

    end

endmodule
