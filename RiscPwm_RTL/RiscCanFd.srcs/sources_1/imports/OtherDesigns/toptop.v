`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/28/2022 09:43:39 PM
// Design Name: 
// Module Name: toptop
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


module toptop(
        /*input [15:0] commands,
        input commit_command,*/
        input clock,
        input reset,
        
        input can_rx,
        output can_tx,
        
        input uart_rx,
        output uart_tx,
        
        output status,
        output status_2,
        output status_3,
        output status_4,
        output clock_out,
        
        input btn_C,
        input btn_U,
        input btn_D,
        input btn_L,
        input btn_R,
        
        output [7:0] uart_byte_out,
        output rx_done
        //input reset_in,
        ///output reset_out,
    );
    
    //wire clk_sys;
    wire res_n;
    wire res_n_out;
    wire scan_enable;
    
    reg [31:0] data_in;
    wire [31:0] data_out;
    reg [15:0] adress;
    reg scs;
    reg srd;
    reg swr;
    reg [3:0] sbe;
    
    wire int;
    
    wire [2:0] test_probe;
    wire [63:0] timestamp;
    
    wire data_out_16;
    
    reg [4:0] ns;
    reg [4:0] cs;
    
    reg [31:0] tcnt;
    reg tcnt_res;
    wire tcnt_ovf;
    
    reg [31:0] stat_cnt;
    reg stat_res;
    wire stat_ovf;
    
    reg [7:0] tclk_cnt;
     
    wire res;
    
    //////////////////////////
    reg [4:0] ut_NS;
    reg [4:0] ut_CS;
    
    reg i_Tx_DV;
    reg [7:0] i_Tx_Byte;
    wire o_Tx_Done;
    
    wire [7:0] o_Rx_Byte;
    wire o_Rx_DV;
    /////////////////////////
    
    reg [4:0] ur_NS;
    reg [4:0] ur_CS;
    
    reg [7:0] q_rx_byte;
    reg [7:0] d_rx_byte;
    
    
    parameter S0  = 5'b00000;
	parameter S1  = 5'b00001;
	parameter S2  = 5'b00010;
	parameter S3  = 5'b00011;
	parameter S4  = 5'b00100;
	parameter S5  = 5'b00101;
	parameter S6  = 5'b00110;
	parameter S7  = 5'b00111;
	parameter S8  = 5'b01000;
	parameter S9  = 5'b01001;
	parameter S10 = 5'b01010;
	parameter S11 = 5'b01011;
	parameter S12 = 5'b01100;
	parameter S13 = 5'b01101;
	parameter S14 = 5'b01110;
	parameter S15 = 5'b01111;
	parameter S16 = 5'b10000;
	parameter S17 = 5'b10001;
	parameter S18 = 5'b10010;
	parameter S19 = 5'b10011;
	parameter S20 = 5'b10100;
	parameter S21 = 5'b10101;
	parameter S22 = 5'b10110;
	parameter S23 = 5'b10111;
	parameter S24 = 5'b11000;
	parameter S25 = 5'b11001;
	parameter S26 = 5'b11010;
	parameter S27 = 5'b11011;
	parameter S28 = 5'b11100;
	parameter S29 = 5'b11101;
	parameter S30 = 5'b11110;
	parameter S31 = 5'b11111;
	
	
    
    can_top_level canfdctrl(
        .clk_sys(clock),
        .res_n(res_n),
        .res_n_out(res_n_out),
        .scan_enable(scan_enable),
        .data_in(data_in),
        .data_out(data_out),
        .adress(adress),
        .scs(scs),
        .srd(srd),
        .swr(swr),
        .sbe(sbe),
        .int(int),
        .can_tx(can_tx),
        .can_rx(can_rx),
        .test_probe(test_probe),
        .timestamp(timestamp)       
    );
    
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
    
    assign res_n=1;
    assign scan_enable=0;
    //assign timestable=0;
    
    assign data_out_16=data_out[16];
    
    assign tcnt_ovf=(tcnt==999999999)?1:0;
    assign status=(stat_cnt<=(29999999+1)/2)?1:0;
    
    assign status_2=reset;
    
    assign status_3=(tcnt<=(99999999+1)/2)?1:0;
    
    assign status_4=(cs>=S25 && cs<=S26);
    
    assign res=(~(reset));
    
    assign clock_out=(tclk_cnt<50)?1:0;
    
    assign uart_byte_out=q_rx_byte;
    
    assign rx_done=o_Rx_DV;
    
    ///////////////////////////////////////////////////////////////////////////////////////////////
    
    always @(posedge clock)
        if(res)
            cs<=S0;
        else
            cs<=ns;
            
    /*always @(cs)
        casex(cs)
            S0 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0000_0001__0;  //Reset SW
            
            S30: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
            S31: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
            
            //S1 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0001_1000_0010_0001_0100_0101_0001_1101__0;  //1821451D -> NBR 500K, SP=80%, SJW=3, old, PRESC=4 
            S1 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0101_0000_0010_0001_0100_0101_0001_1101__0;  //5021451D -> NBR 500K, SP=80%, SJW=10, new, PRESC=4 
            //S1 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0101_0000_0001_0001_0100_0101_0001_1101__0;  //5011451D -> NBR 1M, SP=80%, SJW=10, new, PRESC=4 
            //S1 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0001_1000_0101_0000_1000_0011_1000_1000__0;  //18508388 -> NBR 500K, SP=80%, SJW=3, new , PRESC=5
            //S1 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0101_0000_0101_0000_1000_0011_1000_1000__0;  //50508388 -> NBR 500K, SP=80%, SJW=3, new , PRESC=5
            
            //S2 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0001_1000_0010_0001_0100_0101_0001_1101__0;  //1809451D -> DBR 500K, SP=80%, SJW=3, old, PRESC=4
            //S2 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0001_1000_0000_1001_0100_0101_0001_1101__0;  //1809451D -> DBR 2M, SP=80%, SJW=3, old, PRESC=1
            S2 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0101_0000_0000_1001_0100_0101_0001_1101__0;  //5009451D -> DBR 2M, SP=80%, SJW=10, old, PRESC=1
            //S2 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0001_1000_0010_1000_0100_0001_1000_0100__0;  //18284184 -> DBR 2M, SP=80%, SJW=3, new PRESC=5
            //S2 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0101_0000_0010_1000_0100_0001_1000_0100__0;  //50284184 -> DBR 2M, SP=80%, SJW=10, new PRESC=5
            
            //S3 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set HS, TTM=0, PEX=0, RTLE=0
            //S3 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0011_0000__0;  //Set FD, TTM=1, PEX=0, RTLE=0
            S3 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0001_0000__0;  //Set FD, TTM=0, PEX=0, RTLE=0
            //S3 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0101_1__0000_0000_0000_0100__0000_0000_0000_0001_0000_0000_0001_0000__0;  //Set FD, TTM=0, PEX=0, RTLE=1
            
            S4 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0100_1__0000_0000_0000_0100__0000_0000_0100_0000_0000_0000_0000_0000__0;  //Enable Settings
            
            //S31: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_1_1111_1__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;  //read device ID and version
            //S30: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;  //see device  ID and version for simulation
            
            S5 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_1_1111_1__0000_0000_0010_1100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Read FAULT_STATE[ERA]
            S6 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;  //State for checking FAULT_STATE[ERA]
            
            //S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0000_0100_1000__0;  //Set TX Frame Format, with BRS=0, DLC=8, FDF=0, EXT=1
            //S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0010_1100_1000__0;  //Set TX Frame Format, with BRS=1, DLC=8, FDF=1, EXT=1
            //S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0000_1100_1000__0;  //Set TX Frame Format, with BRS=0, DLC=8, FDF=1, EXT=1
            //S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0000_1100_1111__0;  //Set TX Frame Format, with BRS=0, DLC=15, FDF=1, EXT=1
            //S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0010_1100_1111__0;  //Set TX Frame Format, with BRS=1, DLC=15, FDF=1, EXT=1
            S7 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0010_1000_1000__0;  //Set TX Frame Format, with BRS=1, DLC=8, FDF=1, EXT=0
            
            //S8 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_0100__0001_1010_1011_1100_1101_1110_1111_1100__0;  //Set Frame ID extended
            S8 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_0100__0001_1010_1011_1100_0000_0000_0000_0000__0;  //Set Frame ID standard
            
            S29: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_1000__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set Timestamp_L to 0
            S28: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_1100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set Timestamp_U to 0
            
            S9 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0000__1010_1010_1010_1010_1010_1010_1010_1010__0;  //Set Data 4-1
            
            S10: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0100__1010_1010_1010_1010_1010_1010_1010_1010__0;  //Set Data 8-5
            
            S11: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1000__0001_0011_0001_0010_0001_0000_1000_0000__0;  //Set Data 12-9
            
            S12: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 16-13
            
            
            S13 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 20-17
            
            S14 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 24-21
            
            S15 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 28-25
            
            S16 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 32-29
            
            
            S17 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 36-33
            
            S18 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 40-37
            
            S19 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 44-41
            
            S20 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 48-45
            
            
            S21 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 52-49
            
            S22 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 56-53
            
            S23 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 60-57
            
            S24 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 64-61
            
            
            S25 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0000_0111_0100__0000_0000_0000_0000_0000_0001_0000_0010__1;  //Set Frame Ready
            S27 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0000_0111_0100__0000_0000_0000_0000_0000_0001_0000_0000__1;  //Reet Frame Ready
            
            S26 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
            
            default: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
        endcase
    */
    
    /*
    always @(cs or data_out_16 or tcnt_ovf)
        casex({cs,data_out_16,tcnt_ovf})
            //7'b00000_x_x: ns=S1;    //S0->S1
            
            7'b00000_x_x: ns=S30;
            
            7'b11110_x_x: ns=S31;
            7'b11111_x_x: ns=S1;
            
            
            7'b00001_x_x: ns=S2;    //S1->S2
            7'b00010_x_x: ns=S3;    //S2->S3
            7'b00011_x_x: ns=S4;    //S3->S4
            7'b00100_x_x: ns=S5;    //S4->S5
            
            //7'b00100_x_x: ns=S31;               
            //7'b11111_x_x: ns=S30;
            
            //7'b11110_x_x: ns=S5;
            
            7'b00101_x_x: ns=S6;    //S5->S6
            
            7'b00110_0_x: ns=S5;    //S6->S5
            7'b00110_1_x: ns=S7;    //S6->S7
            
            7'b00111_x_x: ns=S8;
            //7'b01000_x_x: ns=S9;
            
            7'b01000_x_x: ns=S29;
            7'b11101_x_x: ns=S28;
            7'b11100_x_x: ns=S9;
            
            
            
            7'b01001_x_x: ns=S10;
            7'b01010_x_x: ns=S11;
            7'b01011_x_x: ns=S12;
            7'b01100_x_x: ns=S13;
            7'b01101_x_x: ns=S14;
            7'b01110_x_x: ns=S15;
            7'b01111_x_x: ns=S16;
            7'b10000_x_x: ns=S17;
            7'b10001_x_x: ns=S18;
            7'b10010_x_x: ns=S19;
            7'b10011_x_x: ns=S20;
            7'b10100_x_x: ns=S21;
            7'b10101_x_x: ns=S22;
            7'b10110_x_x: ns=S23;
            7'b10111_x_x: ns=S24;           
            7'b11000_x_x: ns=S25;

            7'b11001_x_x: ns=S26;
            //7'b11001_x_x: ns=S27;
           
            7'b11010_x_x: ns=S26;
           
            //7'b11010_x_0: ns=S26;
            //7'b11010_x_1: ns=S25;
            
            
            //7'b11011_x_0: ns=S26;
            
            //7'b11010_x_1: ns=S25;
            
            default:      ns=S0;     
        endcase
     */
    always @(posedge clock)
    begin
        if(tcnt_res)
            tcnt<=0;
        else
            tcnt<=(tcnt<99999999)?tcnt+1:0;
    end
    
    always @(posedge clock)
    begin
        if(res)
            stat_cnt<=0;
        else
            stat_cnt<=(stat_cnt<29999999)?stat_cnt+1:0;
    end
    
    always @(posedge clock)
    begin
        if(res)
            tclk_cnt<=0;
        else
            tclk_cnt<=(tclk_cnt<99)?tclk_cnt+1:0;
    end
    
    //UART Control 
    
    
    
    //UART TX
    
    always @(posedge clock)
        if(res)
            ut_CS<=S0;
        else
            ut_CS<=ut_NS;
    
    always @(ut_CS)
    begin
        casex(ut_CS)
            S0: {i_Tx_DV,i_Tx_Byte}=9'b0_00000000;
            
            S1: {i_Tx_DV,i_Tx_Byte}=9'b1_01000011;
            S11: {i_Tx_DV,i_Tx_Byte}=9'b0_01000011;
            
            S2: {i_Tx_DV,i_Tx_Byte}=9'b1_01010101;
            S12: {i_Tx_DV,i_Tx_Byte}=9'b0_01010101;
            
            S3: {i_Tx_DV,i_Tx_Byte}=9'b1_01000100;
            S13: {i_Tx_DV,i_Tx_Byte}=9'b0_01000100;
            
            S4: {i_Tx_DV,i_Tx_Byte}=9'b1_01001100;
            S14: {i_Tx_DV,i_Tx_Byte}=9'b0_01001100;
            
            S5: {i_Tx_DV,i_Tx_Byte}=9'b1_01010010;
            S15: {i_Tx_DV,i_Tx_Byte}=9'b0_01010010;
            
            default: {i_Tx_DV,i_Tx_Byte}=9'b0_00000000;
        endcase
    end
    
    always @(ut_CS or btn_C or btn_U or btn_D or btn_L or btn_R or o_Tx_Done)        
    begin
        casex({ut_CS,btn_C,btn_U,btn_D,btn_L,btn_R,o_Tx_Done})
            11'b00000_00000_x: ut_NS=S0;
            
            11'b00000_1xxxx_x: ut_NS=S1;
            11'b00000_01xxx_x: ut_NS=S2;
            11'b00000_001xx_x: ut_NS=S3;
            11'b00000_0001x_x: ut_NS=S4;
            11'b00000_00001_x: ut_NS=S5;
            
            11'b00001_xxxxx_x: ut_NS=S11;
            11'b00010_xxxxx_x: ut_NS=S12;
            11'b00011_xxxxx_x: ut_NS=S13;
            11'b00100_xxxxx_x: ut_NS=S14;
            11'b00101_xxxxx_x: ut_NS=S15;
            
            11'b01011_xxxxx_0: ut_NS=S11;
            11'b01011_xxxxx_1: ut_NS=S0;
            
            11'b01100_xxxxx_0: ut_NS=S12;
            11'b01100_xxxxx_1: ut_NS=S0;
            
            11'b01101_xxxxx_0: ut_NS=S13;
            11'b01101_xxxxx_1: ut_NS=S0;
            
            11'b01110_xxxxx_0: ut_NS=S14;
            11'b01110_xxxxx_1: ut_NS=S0;
            
            11'b01111_xxxxx_0: ut_NS=S15;
            11'b01111_xxxxx_1: ut_NS=S0;
            
            
            default:         ut_NS=S0;
        endcase
    end        
    
    always @(posedge clock)
        if(res)
            q_rx_byte<=0;
        else
            if(o_Rx_DV)
                q_rx_byte<=o_Rx_Byte;
                
    always @(posedge clock)
    begin
        casex({o_Rx_DV,o_Rx_Byte})
            //default equivalent
            9'b0__xxxx_xxxx: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
            
            //'0'
            9'b1__0011_0000: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0000_0001__0;
            
            //'1'
            9'b1__0011_0001: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0101_0000_0010_0001_0100_0101_0001_1101__0;  //5021451D -> NBR 500K, SP=80%, SJW=10, new, PRESC=4 
            //'2'
            9'b1__0011_0010: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_0100__0101_0000_0001_0001_0100_0101_0001_1101__0;  //5011451D -> NBR 1M, SP=80%, SJW=10, new, PRESC=4 
            
            //'3'
            9'b1__0011_0011: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0101_0000_0000_1001_0100_0101_0001_1101__0;  //5009451D -> DBR 2M, SP=80%, SJW=10, old, PRESC=1 
            //'4'
            9'b1__0011_0100: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0000_0010_1000__0101_0000_0000_1000_1010_0010_1000_1110__0;  //5008A28E -> DBR 4M, SP=80%, SJW=10, old, PRESC=1 
            
            //'5'
            9'b1__0011_0101: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0001_0000__0;  //Set FD, TTM=0, PEX=0, RTLE=0
            //'6'
            9'b1__0011_0110: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0001_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set HS, TTM=0, PEX=0, RTLE=0
            
            //'7'
            9'b1__0011_0111 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0100_1__0000_0000_0000_0100__0000_0000_0100_0000_0000_0000_0000_0000__0;  //Enable Settings
            
            //'a'
            9'b1__0110_0001 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0010_1000_1000__0;  //Set TX Frame Format, with BRS=1, DLC=8, FDF=1, EXT=0
            //'A'
            9'b1__0100_0001 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0001_0000_0000__0000_0000_0000_0000_0000_0010_1100_1111__0;  //Set TX Frame Format, with BRS=1, DLC=15, FDF=1, EXT=1

            //'b'
            9'b1__0110_0010 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_0100__0001_1010_1011_1100_1101_1110_1111_1100__0;  //Set Frame ID extended
            //'B'
            9'b1__0100_0010 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_0100__0001_1010_1011_1100_0000_0000_0000_0000__0;  //Set Frame ID standard
            
            //'c'
            9'b1__0110_0011 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_1000__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set Timestamp_L to 0
            //'d'
            9'b1__0110_0100 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0000_1100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Set Timestamp_U to 0
            
            //'e'
            9'b1__0110_0101 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0000__1010_1010_1010_1010_1010_1010_1010_1010__0;  //Set Data 4-1
            //'f'
            9'b1__0110_0110 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0100__1010_1010_1010_1010_1010_1010_1010_1010__0;  //Set Data 8-5
            //'g'
            9'b1__0110_0111 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1000__0001_0011_0001_0010_0001_0000_1000_0000__0;  //Set Data 12-9
            //'h'
            9'b1__0110_1000 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 16-13
            
            //'E'
            9'b1__0100_0101 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0000__1010_1011_1011_1000_1010_1011_1010_1100__0;  //Set Data 4-1
            //'F'
            9'b1__0100_0110 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_0100__0001_0010_0011_1000_1001_1010_1011_1100__0;  //Set Data 8-5
            //'G'
            9'b1__0100_0111 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1000__1001_1010_1011_1100_1101_1110_1111_1111__0;  //Set Data 12-9
            //'H'
            9'b1__0100_1000 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0001_1100__1010_1100_1100_1010_1010_1100_1100_1010__0;  //Set Data 16-13
            
            //'i'
            9'b1__0110_1001 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 20-17
            //'j'
            9'b1__0110_1010 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 24-21
            //'k'
            9'b1__0110_1011 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 28-25
            //'l'
            9'b1__0110_1100 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0010_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 32-29
            
            //'m'
            9'b1__0110_1101 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 36-33
            //'n'
            9'b1__0110_1110 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 40-37
            //'o'
            9'b1__0110_1111 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 44-41
            //'p'
            9'b1__0111_0000 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0011_1100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 48-45
            
            //'q'
            9'b1__0111_0001 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_0000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 52-49
            //'r'
            9'b1__0111_0010 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_0100__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 56-53
            //'s'
            9'b1__0111_0011 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_1000__0001_0011_0001_0010_0001_0001_0001_0000__0;  //Set Data 60-57
            //'t'
            9'b1__0111_0100 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_1111_1__0000_0001_0100_1100__0001_0011_0001_0010_1100_1010_1111_1101__0;  //Set Data 64-61
            
            //'u'
            9'b1__0111_0101 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0011_1__0000_0000_0111_0100__0000_0000_0000_0000_0000_0001_0000_0010__1;  //Set Frame Ready
            
            //'v'
            9'b1__0111_0110 : {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b1_0_0100_1__0000_0000_0000_0100__0000_0000_0000_0000_0000_0000_0000_0000__0;  //Disable Settings
            
            default: {swr,srd,sbe,scs,adress,data_in,tcnt_res} = 56'b0_0_0000_0__0000_0000_0000_0000__0000_0000_0000_0000_0000_0000_0000_0000__0;
        endcase
    end    
    
    
endmodule
