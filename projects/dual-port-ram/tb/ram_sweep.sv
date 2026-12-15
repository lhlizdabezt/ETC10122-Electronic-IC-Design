`timescale 1ns/1ps
`default_nettype none

// Supplemental RTL regression for the 16 x 8 configuration. The original
// course testbench remains the reference for the reported 12 directed checks.
module ram_sweep;
    reg clk = 0, r = 0;
    reg we_a, re_a, we_b, re_b;
    reg [3:0] addr_a, addr_b;
    reg [7:0] wdata_a, wdata_b;
    wire [7:0] rdata_a, rdata_b;
    reg [7:0] reference [0:15];
    reg [7:0] expected_a, expected_b;
    integer a, b, code, count = 0, excluded = 0;

    ram_2port dut (.*);
    always #5 clk = ~clk;

    // Drive at the falling edge. Read the old reference words before
    // storing new data, then compare both outputs after the rising edge.
    task automatic step(input [3:0] aa, ab, input [3:0] enables,
                        input [7:0] da, db);
        begin
            @(negedge clk);
            addr_a = aa;
            addr_b = ab;
            {we_a, re_a, we_b, re_b} = enables;
            wdata_a = da;
            wdata_b = db;
            if (we_a && we_b && aa == ab)
                $fatal(1, "Illegal write collision at %h", aa);
            if (re_a) expected_a = reference[aa];
            if (re_b) expected_b = reference[ab];
            if (we_a) reference[aa] = da;
            if (we_b) reference[ab] = db;
            @(posedge clk);
            #1;
            if ({rdata_a, rdata_b} !== {expected_a, expected_b})
                $fatal(1, "A=%h B=%h controls=%b expected=%h:%h got=%h:%h",
                       aa, ab, enables, expected_a, expected_b, rdata_a, rdata_b);
        end
    endtask

    task automatic reset_outputs;
        begin
            // Pulse reset strictly between rising edges.
            #1 r = 1;
            #1;
            if ({rdata_a, rdata_b} !== 16'b0)
                $fatal(1, "Asynchronous reset did not clear both outputs");
            expected_a = 0;
            expected_b = 0;
            #1 r = 0;
        end
    endtask

    initial begin
        reset_outputs();
        for (a = 0; a < 16; a = a + 2)
            step(a, a+1, 4'b1010, 8'h80+a, 8'h81+a);
        for (a = 0; a < 16; a = a + 1)
            for (b = 0; b < 16; b = b + 1)
                for (code = 0; code < 16; code = code + 1) begin
                    if (a == b && code[3] && code[1])
                        excluded = excluded + 1;
                    else begin
                        step(a, b, code, 8'h55 ^ count, 8'haa ^ count);
                        count = count + 1;
                    end
                end
        // Make each output nonzero before the pulse, then read back every
        // address from both ports to check that reset preserved the array.
        step(0, 1, 4'b1010, 8'hc3, 8'h3c);
        step(0, 1, 4'b0101, 0, 0);
        reset_outputs();
        for (a = 0; a < 16; a = a + 1)
            step(a, 15-a, 4'b0101, 0, 0);
        if (count != 4032 || excluded != 64)
            $fatal(1, "Unexpected sweep counts");
        $display("PASS: %0d legal address/control combinations, %0d excluded collisions.", count, excluded);
        $finish;
    end
endmodule

`default_nettype wire
