module uart (
    input   sys_clk, sys_rst_l, xmitH, uart_REC_dataH,
    input   [7:0] xmit_dataH,

    output uart_XMIT_dataH, xmit_doneH, rec_readyH, rec_busy, xmit_active,
    output [7:0] rec_dataH,
    output  uart_clk
);

// Instantiate the u_baud module
u_baud baud_mod (
    .sys_clk(sys_clk), 
    .sys_rst_l(sys_rst_l), 
    .uart_clk(uart_clk)
);

// Instantiate the u_rec module
u_rec receiver (
    .uart_clk(uart_clk), 
    .sys_rst_l(sys_rst_l), 
    .uart_REC_dataH(uart_REC_dataH),
    .rec_readyH(rec_readyH), 
    .rec_dataH(rec_dataH), 
    .rec_busy(rec_busy)
);

// Instantiate the u_xmit module
u_xmit transmitter(
    .uart_clk(uart_clk), 
    .xmitH(xmitH), 
    .xmit_dataH(xmit_dataH), 
    .uart_XMIT_dataH(uart_XMIT_dataH),
    .sys_rst_l(sys_rst_l), 
    .xmit_active(xmit_active), 
    .xmit_doneH(xmit_doneH)
);

endmodule