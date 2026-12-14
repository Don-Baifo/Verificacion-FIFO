module mi_fifo (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       wr_en,
    input  logic [7:0] din,
    output logic       full,
    input  logic       rd_en,
    output logic [7:0] dout,
    output logic       empty
);

    logic [7:0] mem [0:3];   // Memoria de 4 cajones de 8 bits
    logic [1:0] wr_ptr;      // Puntero de escritura
    logic [1:0] rd_ptr;      // Puntero de lectura
    logic [2:0] count;       // Contador de elementos (0 a 4)

    assign full  = (count == 3'd4);
    assign empty = (count == 3'd0);
    assign dout  = mem[rd_ptr];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= 2'd0;
            rd_ptr <= 2'd0;
            count  <= 3'd0;
        end else begin
            // Escritura válida (cuando wr_en=1 y no está llena)
            if (wr_en && !full) begin
                mem[wr_ptr] <= din;
                wr_ptr      <= wr_ptr + 2'd1;
            end
            // Lectura válida (cuando rd_en=1 y no está vacía)
            if (rd_en && !empty) begin
                rd_ptr      <= rd_ptr + 2'd1;
            end
            // Actualización del contador
            if ((wr_en && !full) && !(rd_en && !empty)) begin
                count <= count + 3'd1;
            end else if ((rd_en && !empty) && !(wr_en && !full)) begin
                count <= count - 3'd1;
            end
        end
    end

endmodule