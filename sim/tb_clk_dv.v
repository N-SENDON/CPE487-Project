`timescale 1ns / 1ps
module tb_clk_dv;
    reg clk = 0;
    reg reset = 1;
    wire clk_onehz, clk_twohz, clk_fast, clk_blink;
    wire tick_onehz, tick_twohz, tick_display, tick_animation;

    clk_dv #(
        .CLK_FREQ(80), .DISPLAY_HZ(10),
        .BLINK_HZ(4), .ANIMATION_HZ(20)
    ) dut (
        .clk(clk), .reset(reset),
        .clk_onehz(clk_onehz), .clk_twohz(clk_twohz),
        .clk_fast(clk_fast), .clk_blink(clk_blink),
        .tick_onehz(tick_onehz), .tick_twohz(tick_twohz),
        .tick_display(tick_display), .tick_animation(tick_animation)
    );

    always #5 clk = ~clk;
    integer cycle;

    task check_reset;
        begin
            @(posedge clk);
            #1;
            if ({clk_onehz, clk_twohz, clk_fast, clk_blink,
                 tick_onehz, tick_twohz, tick_display, tick_animation} !== 8'b0)
                $fatal(1, "Reset did not clear timing outputs");
        end
    endtask

    task check_timing;
        input integer cycles;
        begin
            for (cycle = 1; cycle <= cycles; cycle = cycle + 1) begin
                @(posedge clk);
                #1;
                if (clk_onehz !== ((cycle / 40) % 2 == 1) ||
                    clk_twohz !== ((cycle / 20) % 2 == 1) ||
                    clk_fast !== ((cycle / 4) % 2 == 1) ||
                    clk_blink !== ((cycle / 10) % 2 == 1))
                    $fatal(1, "Incorrect divided clock at cycle %0d", cycle);

                // Enables coincide with rising divided-clock edges.
                if (tick_onehz !== (cycle % 80 == 40) ||
                    tick_twohz !== (cycle % 40 == 20) ||
                    tick_display !== (cycle % 8 == 4) ||
                    tick_animation !== (cycle % 4 == 0))
                    $fatal(1, "Incorrect enable timing at cycle %0d", cycle);
            end
        end
    endtask

    initial begin
        check_reset;
        @(negedge clk); reset = 0;
        check_timing(173);
        @(negedge clk); reset = 1;
        check_reset;
        @(negedge clk); reset = 0;
        check_timing(160);
        $display("Clock divider checks passed");
        $finish;
    end
endmodule
