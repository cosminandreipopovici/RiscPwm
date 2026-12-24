`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/01/2022 05:34:58 PM
// Design Name: 
// Module Name: system_no_cpu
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


module system_no_cpu(
    input clock,
    input reset,
    input uart_rx,
    output uart_tx,
    output [15:0] system_debug_outs
    );
    
    wire        dbg_datamem_enbl;
    wire [15:0] dbg_datamem_addr;
    wire [31:0] dbg_datamem_wdat;
    wire [31:0] dbg_datamem_rdat;
    
    wire        can_datamem_enbl;
    wire [15:0] can_datamem_addr;
    wire [31:0] can_datamem_wdat;
    wire [31:0] can_datamem_rdat;
    
    wire        cpu_datamem_enbl;
    wire [15:0] cpu_datamem_addr;
    wire [31:0] cpu_datamem_wdat;
    wire [31:0] cpu_datamem_rdat;
    
    wire        dbg_progmem_enbl;
    wire [15:0] dbg_progmem_addr;
    wire [31:0] dbg_progmem_wdat;
    wire [31:0] dbg_progmem_rdat;
    
    wire        cpu_progmem_enbl;
    wire [15:0] cpu_progmem_addr;
    wire [31:0] cpu_progmem_wdat;
    wire [31:0] cpu_progmem_rdat;
    
    wire reset_out_riscv;
    
    assign can_datamem_enbl = 0;
    assign can_datamem_addr = 0;
    assign can_datamem_wdat = 0;
    assign can_datamem_rdat = 0;
    
    assign cpu_datamem_enbl = 0;
    assign cpu_datamem_addr = 0;
    assign cpu_datamem_wdat = 0;
    assign cpu_datamem_rdat = 0;
    
    assign cpu_progmem_enbl = 0;
    assign cpu_progmem_addr = 0;
    assign cpu_progmem_wdat = 0;
    assign cpu_progmem_rdat = 0;
    
    
    
    program_memory progmem(
        .clk(clock),
        .write_en(cpu_progmem_enbl),
        .write_data(cpu_progmem_wdat),
        .address(cpu_progmem_addr[11:0]),
        .read_data(cpu_progmem_rdat),
        .dbg_write_en(dbg_progmem_enbl),
        .dbg_write_data(dbg_progmem_wdat),
        .dbg_address(dbg_progmem_addr[11:0]),
        .dbg_read_data(dbg_progmem_rdat)
    );
    
    data_memory datamem(
        .clk(clock),
        .write_en(cpu_datamem_enbl),
        .write_data(cpu_datamem_wdat),
        .address(cpu_datamem_addr[11:0]),
        .read_data(cpu_datamem_rdat),
        .dbg_write_en(dbg_datamem_enbl),
        .dbg_write_data(dbg_datamem_wdat),
        .dbg_address(dbg_datamem_addr[11:0]),
        .dbg_read_data(dbg_datamem_rdat),
        .can_write_en(can_datamem_enbl),
        .can_write_data(can_datamem_wdat),
        .can_address(can_datamem_addr[11:0])           
        );
    
    UartDebugger uartdebug(
        .reset(~reset),
        .clock(clock),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .reset_out_riscv(reset_out_riscv),
        .datamem_enbl(dbg_datamem_enbl),
        .datamem_addr(dbg_datamem_addr),
        .datamem_wdat(dbg_datamem_wdat),
        .datamem_rdat(dbg_datamem_rdat),
        .progmem_enbl(dbg_progmem_enbl),
        .progmem_addr(dbg_progmem_addr),
        .progmem_wdat(dbg_progmem_wdat),
        .progmem_rdat(dbg_progmem_rdat),
        .debug_outs(system_debug_outs)
    );
    
endmodule
