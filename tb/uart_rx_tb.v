`timescale 1ns/1ps

module uart_rx_tb;

    localparam CLKS_PER_BIT = 434;
    localparam CLOCK_PERIOD = 20;

    reg clk;
    reg reset_n;
    reg serial_in;

    wire [7:0] received_data;
    wire receive_done;

    integer errors;
    integer test_num;
    integer i;

    reg [7:0] test_vector [0:1];
    reg [7:0] expected_data;

    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .reset_n(reset_n),
        .serial_in(serial_in),
        .received_data(received_data),
        .receive_done(receive_done)
    );

    initial begin
        clk = 1'b0;
        forever #(CLOCK_PERIOD/2) clk = ~clk;
    end

    initial begin
        $dumpfile("uart_rx.vcd");
        $dumpvars(0, uart_rx_tb);
    end

    initial begin
        errors = 0;

        test_vector[0] = 8'hA5;
        test_vector[1] = 8'h3C;

        reset_n = 1'b0;
        serial_in = 1'b1;

        repeat(3) @(posedge clk);
        #1;

        if(receive_done == 1'b0 && received_data == 8'h00) begin
            $display("PASS: RESET CHECK");
        end else begin
            $display("FAIL: RESET CHECK");
            errors = errors + 1;
        end

        @(negedge clk);
        reset_n = 1'b1;

        repeat(2) @(posedge clk);
        #1;

        if(receive_done == 1'b0) begin
            $display("PASS: IDLE CHECK AFTER RESET");
        end else begin
            $display("FAIL: IDLE CHECK AFTER RESET");
            errors = errors + 1;
        end

        for(test_num = 0; test_num < 2; test_num = test_num + 1) begin

            expected_data = test_vector[test_num];

            @(negedge clk);
            serial_in = 1'b0;
            
            repeat(CLKS_PER_BIT) @(posedge clk);

            for(i = 0; i < 8; i = i + 1) begin
                serial_in = expected_data[i];
                repeat(CLKS_PER_BIT) @(posedge clk);
            end

            serial_in = 1'b1;

            @(posedge receive_done);

            if(received_data === expected_data) begin
                $display("PASS: RECEIVED DATA %0h", expected_data);
            end else begin
                $display("FAIL: EXPECTED %0h GOT %0h", expected_data, received_data);
                errors = errors + 1;
            end

            @(posedge clk);
            #1;

            if(receive_done == 1'b0) begin
                $display("PASS: RECEIVE DONE PULSE CHECK");
            end else begin
                $display("FAIL: RECEIVE DONE PULSE CHECK");
                errors = errors + 1;
            end
            
            repeat(CLKS_PER_BIT) @(posedge clk);
        end

        if(errors == 0) begin
            $display("ALL UART RECEIVER TESTS PASSED");
        end else begin
            $display("UART RECEIVER TEST FAILED: %0d ERRORS", errors);
        end

        repeat(5) @(posedge clk);
        $finish;
    end

endmodule
