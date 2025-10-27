`timescale 1ns / 1ps

module main(
    input clk,
    input PS2_data,
    input PS2_clk,
    output [7:0] AN,
    output [6:0] SEG
    );
    
wire [31:0] res;
wire  err;
wire RO;
wire R_O;
wire [3:0] PS2_out;
wire [2:0] flag;

algor aut(
    .clk(clk),
    .in(PS2_out),
    .flag(flag),
    .PS2_ro(R_O),
    .res(res),
    .err(err),
    .RO(RO)
);
 
reg [31:0] NUMBER;
reg [7:0] MASK;
reg re;

PS2_Manager PSM(
    .clk(clk),
    .PS2_dat(PS2_data),
    .PS2_clk(PS2_clk),
    .R_O(R_O),
    .out(PS2_out),
    .flags(flag)
);

initial
     begin
         NUMBER = 0;
         MASK <= 8'b11111111;
         re <= 0;
     end
     
always@(posedge clk)
    if (flag == 3'b100)
        begin
            NUMBER = 0;
            MASK <= 8'b11111111;
            re <= 1;
        end
    else if (RO && err)
        begin
            NUMBER <= {3'b0, err, 28'b0};
            MASK <= 8'b01111111;
        end
    else if (RO)
         begin
              NUMBER <= {8'b0, res};
              MASK <= 8'b0;

         end
    else
        re <= 0;
 
wire clk_div_out;

clk_divider #(.size(11)) clk_div(
     .clk(clk),
     .clk_div(clk_div_out)
);

SevenSegmentLED sev_seg_LED(
     .clk(clk_div_out),
     .reset(re),
     .NUMBER(NUMBER),
     .MASK(MASK),
     .AN(AN),
     .SEG(SEG)
);    
endmodule
