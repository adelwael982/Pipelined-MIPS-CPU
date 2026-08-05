module gpio (
    input clk, rst_n, gpio_sel,
    input mem_read, mem_write,
    input [31:0] addr,      
    input [31:0] data_in,
    output reg [31:0] rdata_out,
    inout [31:0] gpio_pin
);
    localparam DATA_ADDR = 32'h4000_0000;
    localparam DIR_ADDR  = 32'h4000_0004;

    reg [31:0] direction;
    reg [31:0] pins_out;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            direction <= 0;
            pins_out  <= 0;
        end
        else if (gpio_sel && mem_write) begin
            if (addr == DATA_ADDR)
                pins_out <= data_in;
            else if (addr == DIR_ADDR)
                direction <= data_in;
        end
    end

    assign gpio_pin = direction ? pins_out : {32{1'bz}};

    always @(*) begin
        if (gpio_sel && mem_read) begin
            if (addr == DATA_ADDR)
                rdata_out = gpio_pin;
            else if (addr == DIR_ADDR)
                rdata_out = direction;
            else
                rdata_out = 32'bx;
        end
        else
            rdata_out = 32'bx;
    end
endmodule