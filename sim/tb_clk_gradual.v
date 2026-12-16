`timescale 1ns / 1ps
module tb_clk_gradual;
    reg clk = 0;
    reg reset = 1;
    reg tick_animation = 0;
    reg is_spinning = 0;
    reg [3:0] stops = 4'b1111;
    wire [3:0] updates;

    clk_gradual dut (
        .clk(clk), .reset(reset), .tick_animation(tick_animation),
        .is_spinning(is_spinning),
        .stop1(stops[0]), .stop2(stops[1]),
        .stop3(stops[2]), .stop4(stops[3]),
        .update1(updates[0]), .update2(updates[1]),
        .update3(updates[2]), .update4(updates[3])
    );

    always #5 clk = ~clk;

    integer t, r;
    integer count [0:3];
    integer stop_time [0:3];
    integer elapsed, remaining, delay_ticks;
    reg [3:0] expected;

    task pulse;
        begin
            @(negedge clk); tick_animation = 1;
            @(posedge clk); #1;
        end
    endtask

    task gap;
        begin
            @(negedge clk); tick_animation = 0;
            @(posedge clk); #1;
            if (updates !== 4'b0000)
                $fatal(1, "Update pulse lasted more than one clock");
        end
    endtask

    task play_round;
        begin
            @(negedge clk);
            is_spinning = 1;
            stops = 0;
            elapsed = 0;
            for (r = 0; r < 4; r = r + 1)
                count[r] = 0;

            for (t = 1; t <= 305; t = t + 1) begin
                @(negedge clk);
                for (r = 0; r < 4; r = r + 1)
                    stops[r] = (t > stop_time[r]);

                expected = 0;
                for (r = 0; r < 4; r = r + 1) begin
                    remaining = stop_time[r] - elapsed;
                    if (remaining > 100) delay_ticks = 4;
                    else if (remaining > 75) delay_ticks = 6;
                    else if (remaining > 50) delay_ticks = 10;
                    else if (remaining > 25) delay_ticks = 15;
                    else delay_ticks = 25;

                    if (stops[r]) count[r] = 0;
                    else begin
                        count[r] = count[r] + 1;
                        if (count[r] >= delay_ticks) begin
                            expected[r] = 1;
                            count[r] = 0;
                        end
                    end
                end
                tick_animation = 1;
                @(posedge clk); #1;
                if (updates !== expected)
                    $fatal(1, "Incorrect animation update at tick %0d", t);
                if (elapsed < 300) elapsed = elapsed + 1;
                gap;
            end

            @(negedge clk); is_spinning = 0;
            pulse;
            if (updates !== 0) $fatal(1, "Update during idle");
            gap;
        end
    endtask

    initial begin
        stop_time[0] = 150;
        stop_time[1] = 200;
        stop_time[2] = 250;
        stop_time[3] = 300;

        repeat (2) @(negedge clk);
        reset = 0;
        pulse;
        if (updates !== 0) $fatal(1, "Update before spin");
        gap;
        play_round;
        play_round;

        // Reset during an active round and verify fresh timing.
        @(negedge clk); is_spinning = 1; stops = 0;
        repeat (3) begin pulse; gap; end
        @(negedge clk); reset = 1;
        pulse;
        if (updates !== 0) $fatal(1, "Update during reset");
        gap;
        @(negedge clk); reset = 0;
        repeat (3) begin
            pulse;
            if (updates !== 0) $fatal(1, "Counter not reset");
            gap;
        end
        pulse;
        if (updates !== 4'b1111) $fatal(1, "Incorrect restart interval");
        gap;
        $display("Reel animation checks passed");
        $finish;
    end
endmodule
