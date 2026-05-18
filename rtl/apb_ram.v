module apb_ram #(
                    // device parameters
                    parameter ADDR_BUS_WIDTH=32,        // Width of Address bus i.e. PADDR
                    parameter DATA_BUS_WIDTH=32,        // Width of Data bus (i.e. PWDATA and PRDATA)
                    parameter MEMSIZE=64,               // RAM memory Size
                    parameter PIPELINE_OUTPUT = 1'b0,   //enalbe pipeline 
                    parameter MEM_BLOCK_SIZE=8)(     // Maximum cycle delay for read and write operation
                    // IO ports
                    input  wire                         PRESETn,
                    input  wire                         PCLK,
                    input  wire                         PSEL,
                    input  wire                         PENABLE,
                    input  wire                         PWRITE,
                    input  wire [ADDR_BUS_WIDTH-1:0]    PADDR,
                    input  wire [DATA_BUS_WIDTH-1:0]    PWDATA,
                    output      [DATA_BUS_WIDTH-1:0]    PRDATA,
                    output                              PREADY,
                    output                              PSLVERR
                    );


reg mem_wr_en;
reg mem_rd_en;

reg pready_reg = 1'b0;
reg pready_next;
reg pready_reg_pipe = 1'b0;

reg [DATA_BUS_WIDTH-1:0]  prdata_reg = 0;

reg [DATA_BUS_WIDTH-1:0]  prdata_reg_pipe = 0;

reg [DATA_BUS_WIDTH-1:0] memory [MEMSIZE-1:0];


assign PREADY = PIPELINE_OUTPUT ? pready_reg_pipe : pready_reg ;
assign PRDATA = PIPELINE_OUTPUT ? prdata_reg_pipe : prdata_reg ;

always@(*)
begin
    mem_wr_en = 1'b0;
    mem_rd_en = 1'b0;
    pready_next = 1'b0;
    if(PSEL && !PREADY &&(PIPELINE_OUTPUT || !pready_reg_pipe) )
    begin
        pready_next = 1'b1;
        if(PWRITE)
            mem_wr_en = 1'b1;
        else
            mem_rd_en = 1'b1;
    end
end

integer i;

always@(posedge PCLK)
begin
    if(!PRESETn)
        pready_reg<= 1'b0;
    else
    begin
    pready_reg <= pready_next;
    
    if(mem_wr_en  )
        memory[PADDR] <= PWDATA;
    else if (mem_rd_en)
        prdata_reg <= memory[PADDR];
    prdata_reg_pipe <= prdata_reg;
    pready_reg_pipe <= pready_reg;

    end  
end

endmodule
