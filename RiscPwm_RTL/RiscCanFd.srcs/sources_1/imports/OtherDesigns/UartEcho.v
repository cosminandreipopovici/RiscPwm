`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/05/2022 07:19:15 PM
// Design Name: 
// Module Name: UartEcho
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module UartEcho(
    input clock,
    input reset,
    input uart_rx,
    output uart_tx,
    output reg [15:0] system_debug_outs
    );
    
    wire i_Tx_DV;
    wire [7:0] i_Tx_Byte;
    wire o_Tx_Done;
    
    wire [7:0] o_Rx_Byte;
    wire o_Rx_DV;
    
    wire        comm_comt;
    wire [7:0]  comm_type;
    wire [15:0] comm_addr;
    wire [31:0] comm_data;
    
//    reg        comm_comt;
//    wire [7:0]  comm_type;
//    wire [15:0] comm_addr;
//    reg [31:0] comm_data;
    
    wire Comm_comt;
    wire [7:0] Comm_data;
    
    wire [3:0] debug_unused;
    wire [3:0] debug_unused2;
    wire Tx_NotDone;
    
    reg [1:0] aux;
    
    assign Comm_comt=comm_comt;
    assign Comm_data=comm_data;
    
    
    uart uartctrl(
        .i_Clock(clock),
        .i_Tx_DV(i_Tx_DV),
        .i_Tx_Byte(i_Tx_Byte),
        .o_Tx_Done(o_Tx_Done),
        .o_Tx_Serial(uart_tx),
        .i_Rx_Serial(uart_rx), 
        .o_Rx_DV(o_Rx_DV),
        .o_Rx_Byte(o_Rx_Byte)
    );
    
    CommandTranslator CommandTranslator_DUT(
        .reset(~reset),
        .clock(clock),
        .o_Rx_DV(o_Rx_DV),
        .o_Rx_Byte(o_Rx_Byte),
        .comm_comt(comm_comt),
        .comm_type(comm_type),
        .comm_addr(comm_addr),
        .comm_data(comm_data)
    );
    
    /*Bytes2Command CommandTranslator_DUT(
        .reset(reset),
        .clock(clock),
        .o_Rx_DV(o_Rx_DV),
        .o_Rx_Byte(o_Rx_Byte),
        .comm_comt(comm_comt),
        .comm_type(comm_type),
        .comm_addr(comm_addr),
        .comm_data(comm_data),
        .lt_cs(debug_unused)
    );*/
    
    UWORDsender uart_word_sender(
        //.lt_cs(lt_cs),
        //.reset(~reset),
        .reset(~reset),
        .clock(clock),
        .word_to_send(comm_data),
        .EN(comm_comt),
        .o_Tx_Done(o_Tx_Done),
        .i_Tx_DV(i_Tx_DV),
        .i_Tx_Byte(i_Tx_Byte),
        .Tx_NotDone(Tx_NotDone),
        .lt_cs(debug_unused2)
    );
    
    always @(posedge clock)
        if(o_Rx_DV)
            system_debug_outs<={8'h00,o_Rx_Byte};
    
endmodule
