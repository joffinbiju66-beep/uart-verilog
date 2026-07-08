module uart_tx #(
parameter CLKS_PER_BIT = 434
)(
    input wire clk,
    input wire reset_n,
    input wire transmit_start,
    input wire [7:0] transmit_data,

    output reg serial_out,
    output reg transmit_busy,
    output reg transmit_done
);

localparam STATE_IDLE  = 2'b00;
localparam STATE_START = 2'b01;
localparam STATE_DATA  = 2'b10;
localparam STATE_STOP  = 2'b11;

reg [1:0] current_state;
reg [8:0] baud_counter;
reg [2:0] bit_counter;
reg [7:0] shift_register;

wire baud_tick;

assign baud_tick = (baud_counter == CLKS_PER_BIT - 1); 

always @(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        current_state  <= STATE_IDLE;
        baud_counter   <= 0;
        bit_counter    <= 0;
        shift_register <= 0;
        serial_out     <= 1'b1;
        transmit_busy  <= 1'b0;
        transmit_done  <= 1'b0;
    end
    else begin
        if(current_state == STATE_IDLE) begin
            baud_counter <= 0;
        end
        else if(baud_counter == CLKS_PER_BIT - 1) begin
            baud_counter <= 0;
        end
        else begin
            baud_counter <= baud_counter + 1;
        end

        transmit_done <= 1'b0;

        case(current_state)

            STATE_IDLE: begin
                serial_out    <= 1'b1;
                transmit_busy <= 1'b0;
                bit_counter   <= 0;

                if(transmit_start) begin
                    current_state  <= STATE_START;
                    shift_register <= transmit_data;
                    transmit_busy  <= 1'b1;
                end
            end

            STATE_START: begin
                serial_out    <= 1'b0;
                transmit_busy <= 1'b1;

                if(baud_tick) begin
                    current_state <= STATE_DATA;
                end
            end

            STATE_DATA: begin
                serial_out    <= shift_register[0];
                transmit_busy <= 1'b1;

                if(baud_tick) begin
                    shift_register <= {1'b0, shift_register[7:1]};

                    if(bit_counter < 3'd7) begin
                        bit_counter <= bit_counter + 1;
                    end
                    else begin
                        current_state <= STATE_STOP;
                        bit_counter   <= 0;
                    end
                end
            end

            STATE_STOP: begin
                serial_out    <= 1'b1;
                transmit_busy <= 1'b1;

                if(baud_tick) begin
                    current_state  <= STATE_IDLE;
                    transmit_done  <= 1'b1;
                    transmit_busy  <= 1'b0;
                end
            end

        endcase
    end
end

endmodule
