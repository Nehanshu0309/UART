module u_rec #(parameter WORD_LEN = 8) (
    input sys_rst_l,
    input uart_clk,
    input uart_REC_dataH,
    output reg rec_readyH,
    output reg rec_busy,
    output reg [WORD_LEN-1:0] rec_dataH
);
    reg [1:0] current_state, next_state;
    reg [1:0] rx_sync;
    reg [3:0] baud_counter;
    reg [3:0] bit_counter;
    reg [WORD_LEN-1:0] shift_reg;

    localparam IDLE      = 2'b00,
               WAIT_BAUD = 2'b01,
               RECEIVE   = 2'b10,
               STOP_BIT  = 2'b11;

    always @(posedge uart_clk or negedge sys_rst_l) begin
        if (!sys_rst_l) begin
            current_state <= IDLE;
            rx_sync   <= 2'b00;
            shift_reg <= 0;
            rec_dataH <= 0;
            rec_readyH = 1'b1;
            baud_counter <= 0;
            bit_counter <= 0;
            rec_busy <= 0;
        end
        else begin
            current_state <= next_state;
            rx_sync[0] <= uart_REC_dataH; // 2-stage synchronizers
            rx_sync[1] <= rx_sync[0];
        end
    end

    always @(posedge uart_clk or negedge sys_rst_l) begin
        if (!sys_rst_l)     baud_counter <= 4'd0;
        else begin
            if ((current_state == WAIT_BAUD) ||(current_state == STOP_BIT)) baud_counter <= baud_counter + 1'b1;
            else              baud_counter <= 4'b0000;
        end
    end

    always @(*) begin
        next_state = current_state;
        case(current_state)
        IDLE: begin
            rec_busy  = 1'b0;
            if (!uart_REC_dataH) begin
                next_state = WAIT_BAUD;
                rec_busy  = 1'b1;
                rec_readyH = 1'b0;
            end
            else next_state = IDLE;
            bit_counter = 0;
        end
        WAIT_BAUD: begin
            // Start bit midpoint sample
            if (bit_counter == 0) begin
                if (baud_counter == 4'b0110)   
                    begin
                        if(uart_REC_dataH == 0) next_state = RECEIVE;
                        else next_state = IDLE;
                     end
                else                            next_state = WAIT_BAUD;
            end
            else if (bit_counter == WORD_LEN + 1) begin // stop bit
                if (baud_counter == 4'b1110)    next_state = STOP_BIT;
                else        next_state = WAIT_BAUD;
            end
            else begin // data bits
                if (baud_counter == 4'b1110)    next_state = RECEIVE;
                else        next_state = WAIT_BAUD;
            end
        end
        RECEIVE: begin
            shift_reg = {rx_sync[1], shift_reg[WORD_LEN-1:1]};
            bit_counter = bit_counter + 1'b1;
            next_state = WAIT_BAUD;
        end
        
        STOP_BIT: begin
            if (uart_REC_dataH) begin
                rec_dataH = shift_reg;
                rec_readyH = 1'b1;
            end
            else begin
               rec_readyH = 1'b0;
            end
            rec_busy  = 1'b0;
            next_state = IDLE;
        end
        default: begin
            next_state = IDLE;
        end
        endcase
    end
endmodule