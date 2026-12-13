// One-cycle capture of an aligned triplet; no feedback into replicas.
module tmr_voter #(
    parameter integer W = 4
) (
    input  logic clk,
    input  logic rst,
    input  logic in_valid,
    input  logic [W-1:0] a,
    input  logic [W-1:0] b,
    input  logic [W-1:0] c,
    output logic out_valid,
    output logic [W-1:0] voted,
    output logic [W-1:0] disagreement
);
    always_ff @(posedge clk) begin
        if (rst) begin
            out_valid    <= 1'b0;
            voted        <= '0;
            disagreement <= '0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                voted        <= (a & b) | (a & c) | (b & c);
                disagreement <= (a ^ b) | (a ^ c);
            end
        end
    end
endmodule
