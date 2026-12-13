`timescale 1ns/1ps
module tmr_tb;
    localparam integer W = 4;
    localparam integer WORDS = 1 << W;
    logic clk = 0;
    logic rst;
    logic in_valid;
    logic [W-1:0] a, b, c;
    logic out_valid;
    logic [W-1:0] voted, disagreement;
    logic [W-1:0] last_vote, last_disagreement;
    integer local_cases = 0;
    integer shared_cases = 0;
    integer gap_cases = 0;
    integer reset_cases = 0;
    integer clean_but_wrong = 0;

    tmr_voter #(.W(W)) dut (.*);
    always #5 clk = ~clk;

    task automatic check_outputs(input logic valid, input logic [W-1:0] vote,
                                 input logic [W-1:0] diff);
        if (out_valid !== valid || voted !== vote || disagreement !== diff)
            $fatal(1, "a=%h b=%h c=%h reset=%b valid=%b: got %b %h %h expected %b %h %h",
                   a, b, c, rst, in_valid, out_valid, voted, disagreement, valid, vote, diff);
    endtask

    task automatic drive_reset;
        @(negedge clk);
        rst = 1;
        in_valid = 1;  // reset wins over capture
        a = '1; b = '0; c = '1;
        @(posedge clk); #1;
        check_outputs(0, '0, '0);
        last_vote = '0;
        last_disagreement = '0;
        reset_cases++;
    endtask

    task automatic gap;
        @(negedge clk);
        rst = 0;
        in_valid = 0;
        a = ~a; b = ~b; c = ~c;  // inactive data must not modify captured outputs
        #1;
        check_outputs(1, last_vote, last_disagreement);
        @(posedge clk); #1;
        check_outputs(0, last_vote, last_disagreement);
        gap_cases++;
    endtask

    // The oracle counts simulated replica faults per bit, independently of
    // the DUT's comparison and gate expressions. A wrong bit is the bit
    // opposite to that scenario's shared input.
    task automatic run_word(
        input logic [W-1:0] truth, upstream, ma, mb, mc,
        input logic prev_valid
    );
        logic [W-1:0] assumed_input, expected_vote, expected_diff;
        integer wrong_count;
        @(negedge clk);
        rst = 0;
        in_valid = 1;
        assumed_input = truth ^ upstream;
        a = assumed_input ^ ma;
        b = assumed_input ^ mb;
        c = assumed_input ^ mc;
        for (integer i = 0; i < W; i++) begin
            wrong_count = 0;
            if (ma[i]) wrong_count++;
            if (mb[i]) wrong_count++;
            if (mc[i]) wrong_count++;
            expected_vote[i] = (wrong_count >= 2) ? !assumed_input[i] : assumed_input[i];
            expected_diff[i] = (wrong_count == 1 || wrong_count == 2);
        end
        #1;
        check_outputs(prev_valid, last_vote, last_disagreement);  // before the capture edge
        @(posedge clk); #1;
        check_outputs(1, expected_vote, expected_diff);
        if (expected_vote != truth && expected_diff == '0) clean_but_wrong++;
        last_vote = expected_vote;
        last_disagreement = expected_diff;
    endtask

    initial begin : scenarios
        logic prev_valid;
        rst = 0; in_valid = 0; a = '0; b = '0; c = '0;
        drive_reset();
        prev_valid = 0;
        // All 16 reference words, with all 16^3 triples of local XOR masks.
        for (integer d = 0; d < WORDS; d++) begin
            for (integer m0 = 0; m0 < WORDS; m0++)
                for (integer m1 = 0; m1 < WORDS; m1++)
                    for (integer m2 = 0; m2 < WORDS; m2++) begin
                        run_word(W'(d), '0, W'(m0), W'(m1), W'(m2), prev_valid);
                        prev_valid = 1;
                        local_cases++;
                    end
            gap();
            prev_valid = 0;
        end
        if (clean_but_wrong != WORDS*(WORDS-1)) $fatal(1, "wrong unanimous local count");
        clean_but_wrong = 0;
        // Upstream corruption is already present when all three replicas receive a word.
        for (integer d = 0; d < WORDS; d++)
            for (integer u = 0; u < WORDS; u++) begin
                run_word(W'(d), W'(u), '0, '0, '0, prev_valid);
                prev_valid = 1;
                shared_cases++;
            end
        if (clean_but_wrong != WORDS*(WORDS-1)) $fatal(1, "wrong unanimous shared count");
        drive_reset();
        run_word('1, '0, '0, '0, '0, 0); // resume after reset
        if (local_cases != 65536 || shared_cases != 256 || gap_cases != 16 || reset_cases != 2)
            $fatal(1, "unexpected case counts");
        $display("PASS: %0d local cases, %0d shared cases (%0d unanimous wrong), %0d invalid gaps, %0d resets, and restart",
                 local_cases, shared_cases, clean_but_wrong, gap_cases, reset_cases);
        $finish;
    end
endmodule
