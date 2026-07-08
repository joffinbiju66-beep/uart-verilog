module uart_rx #(
    parameter CLKS_PER_BIT = 434
)(
    input wire clk,
    input wire reset_n,
    input wire serial_in,

    output reg [7:0] received_data,
    output reg receive_done
);


localparam HALF_CLKS_PER_BIT = CLKS_PER_BIT / 2;

localparam STATE_IDLE  = 2'b00;
localparam STATE_START = 2'b01;
localparam STATE_DATA  = 2'b10;
localparam STATE_STOP  = 2'b11;


reg [1:0] current_state;
reg [8:0] baud_counter;
reg [2:0] bit_counter;
reg [7:0] shift_register;


wire half_baud_tick;
wire baud_tick;


assign half_baud_tick = (baud_counter == HALF_CLKS_PER_BIT-1);

assign baud_tick = (baud_counter == CLKS_PER_BIT-1);



always @(posedge clk or negedge reset_n) begin

    if(!reset_n) begin

        baud_counter   <= 0;
        current_state  <= STATE_IDLE;
        bit_counter    <= 0;
        shift_register <= 0;
        received_data  <= 0;
        receive_done   <= 0;

    end

    else begin

        // Baud counter

        if(current_state == STATE_IDLE) begin

            baud_counter <= 0;

        end

        else if(current_state == STATE_START) begin

            if(half_baud_tick)
                baud_counter <= 0;
            else
                baud_counter <= baud_counter + 1;

        end

        else begin

            if(baud_tick)
                baud_counter <= 0;
            else
                baud_counter <= baud_counter + 1;

        end



        receive_done <= 1'b0;



        case(current_state)


            STATE_IDLE: begin

                if(serial_in == 1'b0) begin

                    current_state <= STATE_START;

                end

            end



            STATE_START: begin

                if(half_baud_tick) begin

                    if(serial_in == 1'b0) begin

                        current_state <= STATE_DATA;
                        bit_counter <= 0;

                    end

                    else begin

                        current_state <= STATE_IDLE;

                    end

                end

            end



            STATE_DATA: begin

                if(baud_tick) begin

                    shift_register <= {serial_in, shift_register[7:1]};


                    if(bit_counter < 3'd7) begin

                        bit_counter <= bit_counter + 1;

                    end

                    else begin

                        bit_counter <= 0;
                        current_state <= STATE_STOP;

                    end

                end

            end



            STATE_STOP: begin

                if(baud_tick) begin

                    if(serial_in == 1'b1) begin

                        received_data <= shift_register;
                        receive_done <= 1'b1;

                    end

                    current_state <= STATE_IDLE;

                end

            end


        endcase

    end

end


endmodule
