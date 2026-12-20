`timescale 1ns/1ps
`default_nettype none

// Supplemental check for the default 16-word RAM. Use only the port outputs
// to check retention. A high reset spans one rising edge with both writes on.
module ram_reset;
    reg clk = 0, r = 0;
    reg we_a = 0, re_a = 0, we_b = 0, re_b = 0;
    reg [3:0] addr_a, addr_b;
    reg [7:0] wdata_a, wdata_b;
    wire [7:0] rdata_a, rdata_b;
    integer a, trace;
    reg [7:0] first, second;

    ram_2port dut (.*);
    always #5 clk = ~clk;

    task automatic check(input [7:0] qa, qb, input string phase);
        begin
            if ({rdata_a, rdata_b} !== {qa, qb})
                $fatal(1, "%s at %0t ns: expected %h:%h, got %h:%h",
                       phase, $time, qa, qb, rdata_a, rdata_b);
            if (a == 0)
                $fdisplay(trace, "%0d,%s,%b,%h,%h,%b,%b,%h,%h,%h,%h",
                          $time, phase, r, addr_a, addr_b, we_a, re_a,
                          wdata_a, wdata_b, rdata_a, rdata_b);
        end
    endtask

    // The two ports use identical enables and complementary addresses.
    task automatic drive(input [3:0] index, input bit write_en, read_en,
                         input [7:0] da, db);
        begin
            @(negedge clk);
            addr_a = index;
            addr_b = ~index;
            we_a = write_en;
            we_b = write_en;
            re_a = read_en;
            re_b = read_en;
            wdata_a = da;
            wdata_b = db;
        end
    endtask

    initial begin
        $timeformat(-9, 0, "", 0);
        trace = $fopen("build/ram-reset.csv", "w");
        if (!trace) $fatal(1, "Create the build directory before running");
        $fdisplay(trace, "time_ns,phase,reset,addr_a,addr_b,we_both,re_both,data_a,data_b,out_a,out_b");
        for (a = 0; a < 16; a = a + 1) begin
            first  = 8'ha0 + a;
            second = 8'h50 + a;
            drive(a, 1, 0, first, second);
            drive(a, 0, 1, 0, 0);
            @(posedge clk);
            #1 check(first, second, "Read");

            // Assert between edges. Observe once before and once after the
            // rising edge so a synchronous reset cannot pass by accident.
            drive(a, 1, 1, ~first, ~second);
            #1 r = 1;
            #1 check(0, 0, "Assert");
            @(posedge clk);
            #1 check(0, 0, "Write blocked");

            drive(a, 0, 0, 0, 0);
            #1 r = 0;
            @(posedge clk);
            #1 check(0, 0, "Hold");
            drive(a, 0, 1, 0, 0);
            @(posedge clk);
            #1 check(first, second, "Read back");
            drive(~a, 0, 1, 0, 0);
            @(posedge clk);
            #1 check(second, first, "Swap ports");
        end
        $fclose(trace);
        $display("PASS: 16 reset trials, 6 output comparisons per trial.");
        $finish;
    end
endmodule

`default_nettype wire
