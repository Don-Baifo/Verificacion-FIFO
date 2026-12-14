interface fifo_if (input logic clk);
    logic       rst_n;
    logic       wr_en;
    logic [7:0] din;
    logic       full;
    logic       rd_en;
    logic [7:0] dout;
    logic       empty;

    clocking drv_cb @(posedge clk);
        default input #1step output #1ns;
        output rst_n, wr_en, din, rd_en;
        input  full, dout, empty;
    endclocking

    assert property (@(posedge clk) disable iff (!rst_n) !(full && empty))
        else $error("ERROR FÍSICO: FIFO llena y vacía a la vez");
endinterface

// 2. TRANSACCIÓN
class fifo_transaccion;
    rand bit       wr_en;
    rand bit       rd_en;
    rand bit [7:0] din;

    bit [7:0] dout;
    bit       full;
    bit       empty;

    constraint solo_una_operacion {
        wr_en != rd_en;
        wr_en dist { 1 := 80, 0 := 20 };
    }
endclass

// 3. DRIVER
class fifo_driver;
    virtual fifo_if vif;

    function new(virtual fifo_if vif);
        this.vif = vif;
    endfunction

    task enviar_paquete(fifo_transaccion tr);
        @(vif.drv_cb);
        vif.drv_cb.wr_en <= tr.wr_en;
        vif.drv_cb.rd_en <= tr.rd_en;
        vif.drv_cb.din   <= tr.din;
    endtask
endclass

// 4. MONITOR
class fifo_monitor;
    virtual fifo_if vif;

    function new(virtual fifo_if vif);
        this.vif = vif;
    endfunction

    task capturar_paquete(output fifo_transaccion tr);
        tr = new();
        // Esperamos a que el Driver ponga sus señales (#1ns) y muestreamos antes del siguiente flanco
        #2ns;
        tr.wr_en = vif.wr_en;
        tr.rd_en = vif.rd_en;
        tr.din   = vif.din;
        tr.dout  = vif.dout;
        tr.full  = vif.full;
        tr.empty = vif.empty;
    endtask
endclass


// 5. SCOREBOARD
class fifo_scoreboard;
    bit [7:0] cola[$];

    function void comprobar_paquete(fifo_transaccion tr);
        bit [7:0] esperado;

        if (tr.wr_en && !tr.full) begin
            cola.push_back(tr.din);
            $display("[SCB] WRITE: Dato %0d guardado (Elementos en cola: %0d)", tr.din, cola.size());
        end

        if (tr.rd_en && !tr.empty) begin
            esperado = cola.pop_front();
            if (tr.dout != esperado) begin
                $error("[SCB] FALLO: Esperado=%0d, Leído=%0d", esperado, tr.dout);
            end else begin
                $display("[SCB] READ OK: Dato %0d verificado correctamente", tr.dout);
            end
        end
    endfunction
endclass

// 6. COVERAGE
class fifo_coverage;

    fifo_transaccion tr;

    // Definimos el grupo de cobertura
    covergroup cg_fifo;
        cp_wr    : coverpoint tr.wr_en;
        cp_rd    : coverpoint tr.rd_en;
        cp_full  : coverpoint tr.full;
        cp_empty : coverpoint tr.empty;

        // 1. CROSS ENTRE cp_wr Y cp_full
        Cruce_cp_wr_y_cp_full: cross cp_wr, cp_full;
        // 2. CROSS ENTRE cp_rd Y cp_empty
        Cruce_cp_rd_y_cp_empty: cross cp_rd, cp_empty;
    endgroup

    function new();
        cg_fifo = new();
    endfunction

    function void muestrear(fifo_transaccion t);
        this.tr = t;
        cg_fifo.sample();
    endfunction

endclass

// 7. TOP TESTBENCH
module tb_top;
    logic clk = 0;
    always #5 clk = ~clk;

    fifo_if intf(clk);

    mi_fifo dut (
        .clk   (clk),
        .rst_n (intf.rst_n),
        .wr_en (intf.wr_en),
        .din   (intf.din),
        .full  (intf.full),
        .rd_en (intf.rd_en),
        .dout  (intf.dout),
        .empty (intf.empty)
    );

    fifo_transaccion tr_enviada, tr_recibida;
    fifo_driver      drv;
    fifo_monitor     mon;
    fifo_scoreboard  scb;
	fifo_coverage    cov;

    initial begin
        
        drv = new(intf);
        mon = new(intf);
        scb = new();
	    cov = new();

        intf.rst_n = 0;
        intf.wr_en = 0;
        intf.rd_en = 0;
        #20;
        intf.rst_n = 1;

        repeat (50) begin
            tr_enviada = new();
            assert(tr_enviada.randomize());

            drv.enviar_paquete(tr_enviada);
            mon.capturar_paquete(tr_recibida);
		    cov.muestrear(tr_recibida);
            scb.comprobar_paquete(tr_recibida);
        end
  
        // 1. Ráfaga de llenado (6 escrituras seguidas: llena los 4 cajones + prueba full=1)
        repeat (6) begin
            tr_enviada = new();
            assert(tr_enviada.randomize() with { wr_en == 1; });
            drv.enviar_paquete(tr_enviada);
            mon.capturar_paquete(tr_recibida);
            cov.muestrear(tr_recibida);
            scb.comprobar_paquete(tr_recibida);
        end

        // 2. Ráfaga de vaciado (10 lecturas seguidas: vacía los 4 cajones + prueba empty=1)
        repeat (10) begin
            tr_enviada = new();
            assert(tr_enviada.randomize() with { rd_en == 1; });
            drv.enviar_paquete(tr_enviada);
            mon.capturar_paquete(tr_recibida);
            cov.muestrear(tr_recibida);
            scb.comprobar_paquete(tr_recibida);
        end

        #20;
        $display("========================================");
        $display("COBERTURA FUNCIONAL ALCANZADA: %0.2f %%", cov.cg_fifo.get_inst_coverage());
        $display("========================================");
        $finish;
    end
endmodule

