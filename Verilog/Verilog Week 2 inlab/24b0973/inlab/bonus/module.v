
module hamming(data,clk,rst,datout,chk);
    input wire [0:15] data;
    input wire clk;
    input wire rst;

    output wire [0:15] datout;
    output wire chk;

    reg [0:15] datareg;
    reg chkreg;

    assign datout = datareg;
    assign chk = chkreg;
    reg i;

    initial begin
        for(i =0 ; i < 16 ; i=i+1 ) begin
            datareg[i] = data[i];
        end
    end

    reg a,b,c,d;
    integer pos;

    always @(posedge clk) begin
        if(rst) begin
            datareg = 16'b0000000000000000;
            chkreg = 1'b0;
        end else begin
            #5
            a <= datareg[1]^datareg[3]^datareg[5]^datareg[7]^datareg[9]^datareg[11]^datareg[13]^datareg[15];
            b <= datareg[2]^datareg[3]^datareg[6]^datareg[7]^datareg[10]^datareg[11]^datareg[14]^datareg[15];
            c <= datareg[4]^datareg[5]^datareg[6]^datareg[7]^datareg[12]^datareg[13]^datareg[14]^datareg[15];
            d <= datareg[8]^datareg[9]^datareg[10]^datareg[11]^datareg[12]^datareg[13]^datareg[14]^datareg[15];
            #5
            pos = {a,b,c,d};
            #5
            if(pos == 4'b0000) begin
                chkreg = 1'b0;
            end else begin
                chkreg = 1'b1;
                datareg[pos] = ~datareg[pos];
            end
        end
   end

endmodule