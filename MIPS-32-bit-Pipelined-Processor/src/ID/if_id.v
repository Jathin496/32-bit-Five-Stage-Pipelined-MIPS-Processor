
module if_id(

    input clk,
    input reset,
    input enable,
    input flush,

    input [31:0] pc_plus4_in,
    input [31:0] instruction_in,

    output reg [31:0] pc_plus4_out,
    output reg [31:0] instruction_out

);

    always @(posedge clk) begin

        if (reset) begin

            pc_plus4_out <= 32'b0;
            instruction_out <= 32'b0;

        end

        else if (flush) begin

            pc_plus4_out <= 32'b0;
            instruction_out <= 32'b0;

        end

        else if (enable) begin

            pc_plus4_out <= pc_plus4_in;
            instruction_out <= instruction_in;

        end

    end

endmodule
