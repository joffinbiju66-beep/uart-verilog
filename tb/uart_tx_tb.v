`timescale 1ns/1ps

module uart_tx_tb;

localparam CLKS_PER_BIT = 434;
localparam CLOCK_PERIOD = 20;

reg clk;
reg reset_n;
reg transmit_start;
reg [7:0] transmit_data;
wire serial_out;
wire transmit_busy;
wire transmit_done;

integer errors;
integer i;
integer j;
integer test_num;
integer bit_error;

reg [7:0] expected_data;
reg [7:0] test_vector [0:1];

uart_tx #(
    .CLKS_PER_BIT(CLKS_PER_BIT)
) dut (
    .clk(clk),
    .reset_n(reset_n),
    .transmit_start(transmit_start),
    .transmit_data(transmit_data),
    .serial_out(serial_out),
    .transmit_busy(transmit_busy),
    .transmit_done(transmit_done)
);

initial begin
    clk = 1'b0;
    forever #(CLOCK_PERIOD/2) clk = ~clk;
end

initial begin
    $dumpfile("uart_tx.vcd");
    $dumpvars(0, uart_tx_tb);
end

initial begin
    errors = 0;

    test_vector[0] = 8'hA5;
    test_vector[1] = 8'h3C;

    reset_n = 1'b0;
    transmit_start = 1'b0;
    transmit_data = 8'h00;

    repeat(3) @(posedge clk);
    #1;

    if(serial_out == 1'b1 && transmit_busy == 1'b0 && transmit_done == 1'b0) begin
        $display("PASS: RESET CHECK");
    end
    else begin
        $display("FAIL: RESET CHECK");
        errors = errors + 1;
    end

    @(negedge clk);
    reset_n = 1'b1;

    repeat(2) @(posedge clk);
    #1;

    if(serial_out == 1'b1 && transmit_busy == 1'b0 && transmit_done == 1'b0) begin
        $display("PASS: IDLE CHECK AFTER RESET");
    end
    else begin
        $display("FAIL: IDLE CHECK AFTER RESET");
        errors = errors + 1;
    end

    for(test_num = 0; test_num < 2; test_num = test_num + 1) begin

        expected_data = test_vector[test_num];

        @(negedge clk);
        transmit_data = expected_data;
        transmit_start = 1'b1;

        @(posedge clk);
        #1; 

        if(transmit_busy == 1'b1) begin
            $display("PASS: TRANSMIT BUSY CHECK FOR DATA %0h", expected_data);
        end
        else begin
            $display("FAIL: TRANSMIT BUSY CHECK FOR DATA %0h", expected_data);
            errors = errors + 1;
        end

        @(negedge clk);
        transmit_start = 1'b0;

        bit_error = 0;
        for(j = 0; j < CLKS_PER_BIT; j = j + 1) begin 
            @(posedge clk);
            #1;

            if(serial_out !== 1'b0 && bit_error == 0) begin 
                $display("FAIL: START BIT CHECK FOR DATA %0h", expected_data);
                errors = errors + 1;
                bit_error = 1;
            end
        end

        if(bit_error == 0) begin 
            $display("PASS: START BIT CHECK FOR DATA %0h", expected_data);
        end

        for(i = 0; i < 8; i = i + 1) begin 
            bit_error = 0;
            for(j = 0; j < CLKS_PER_BIT; j = j + 1) begin
                @(posedge clk);
                #1;

                if(serial_out !== expected_data[i] && bit_error == 0) begin
                    $display("FAIL: DATA BIT %0d CHECK FOR DATA %0h", i, expected_data);
                    errors = errors + 1;
                    bit_error = 1;
                end
            end

            if(bit_error == 0) begin
                $display("PASS: DATA BIT %0d CHECK FOR DATA %0h", i, expected_data);
            end
        end

        bit_error = 0;
        for(j = 0; j < CLKS_PER_BIT; j = j + 1) begin 
            @(posedge clk);
            #1;

            if(serial_out !== 1'b1 && bit_error == 0) begin
                $display("FAIL: STOP BIT CHECK FOR DATA %0h", expected_data);
                errors = errors + 1;
                bit_error = 1;
            end
        end

        if(bit_error == 0) begin
            $display("PASS: STOP BIT CHECK FOR DATA %0h", expected_data);
        end

        if(transmit_done == 1'b1 && transmit_busy == 1'b0) begin
            $display("PASS: TRANSMIT DONE CHECK FOR DATA %0h", expected_data);
        end
        else begin
            $display("FAIL: TRANSMIT DONE CHECK FOR DATA %0h", expected_data);
            errors = errors + 1;
        end

        @(posedge clk);
        #1;
        
        if(transmit_done == 1'b0 && serial_out == 1'b1) begin
            $display("PASS: RETURN TO IDLE CHECK FOR DATA %0h", expected_data);
        end
        else begin
            $display("FAIL: RETURN TO IDLE CHECK FOR DATA %0h", expected_data);
            errors = errors + 1;
        end
    end

    if(errors == 0) begin
        $display("ALL UART TRANSMITTER TESTS PASSED");
    end
    else begin
        $display("UART TRANSMITTER TEST FAILED: %0d errors", errors);
    end

    repeat(5) @(posedge clk);
    $finish;
end

endmodule
