`timescale 1ns / 1ps

module tb_uart_loopback;

    localparam CLKS_PER_BIT = 434;
    localparam CLOCK_PERIOD = 20;


    reg clk;
    reg reset_n;

    reg tx_start;
    reg [7:0] tx_data_in;


    wire serial_line;

    wire tx_busy;
    wire tx_done;

    wire rx_done;
    wire [7:0] rx_data_out;


    integer errors;
    integer test_num;

    reg [7:0] test_vector [0:3];
    reg [7:0] expected_data;



    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) TX_DUT (

        .clk(clk),
        .reset_n(reset_n),

        .transmit_start(tx_start),
        .transmit_data(tx_data_in),

        .serial_out(serial_line),

        .transmit_busy(tx_busy),
        .transmit_done(tx_done)

    );



    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) RX_DUT (

        .clk(clk),
        .reset_n(reset_n),

        .serial_in(serial_line),

        .received_data(rx_data_out),
        .receive_done(rx_done)

    );



    // Clock generation

    initial begin

        clk = 1'b0;

        forever #(CLOCK_PERIOD/2) clk = ~clk;

    end



    // Waveform dump

    initial begin

        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, tb_uart_loopback);

    end



    initial begin


        errors = 0;


        test_vector[0] = 8'hA5;
        test_vector[1] = 8'h3C;
        test_vector[2] = 8'hFF;
        test_vector[3] = 8'h00;



        reset_n = 1'b0;

        tx_start = 1'b0;

        tx_data_in = 8'h00;



        // Reset

        repeat(5) @(posedge clk);

        reset_n = 1'b1;

        repeat(5) @(posedge clk);



        $display("STARTING UART LOOPBACK INTEGRATION TEST");



        for(test_num = 0; test_num < 4; test_num = test_num + 1) begin


            expected_data = test_vector[test_num];


            $display("Transmitting Data: %0h...", expected_data);



            // Give data and start transmission

            @(negedge clk);

            tx_data_in = expected_data;

            tx_start = 1'b1;



            @(negedge clk);

            tx_start = 1'b0;



            // Wait until receiver confirms reception

            @(posedge rx_done);



            if(rx_data_out === expected_data) begin

                $display("[PASS] Loopback Successful. Receiver got: %0h",
                         rx_data_out);

            end

            else begin

                $display("[FAIL] Expected: %0h Receiver got: %0h",
                         expected_data,
                         rx_data_out);

                errors = errors + 1;

            end



            // Ensure transmitter completed

            @(posedge tx_done);



            // Idle gap before next transmission

            repeat(5) @(posedge clk);


        end




        if(errors == 0) begin

            $display("ALL UART LOOPBACK TESTS PASSED");

        end

        else begin

            $display("UART LOOPBACK TEST FAILED WITH %0d ERRORS",
                     errors);

        end



        repeat(10) @(posedge clk);


        $finish;


    end


endmodule
