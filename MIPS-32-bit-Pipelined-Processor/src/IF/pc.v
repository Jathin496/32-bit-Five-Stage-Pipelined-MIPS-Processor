
module pc(

    input [31:0] pc_in,
    output reg [31:0] pc_out,

    input clk,
    input reset,
    input enable

);

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            pc_out <= 32'b0;
        end

        else if (enable) begin
            pc_out <= pc_in;
        end

        // If enable = 0, PC holds its value.

    end

endmodule
