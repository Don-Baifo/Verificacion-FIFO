`include "uvm_macros.svh"
import uvm_pkg::*;

// 1. INTERFAZ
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

//2. FIFO SEQUENCER UVM RAND DATA
class fifo_item extends uvm_sequence_item;

    // 1. DECLARA AQUÍ TUS VARIABLES ALEATORIAS (wr_en, rd_en, din de 8 bits)
    // Y TUS VARIABLES DE CAPTURA SIN RAND (dout de 8 bits, full, empty)
	rand bit		    wr_en;
	rand bit 		    rd_en;
	rand bit 	[7:0]	din;    

	bit	   [7:0]	dout;
	bit		        full;
	bit 		    empty;



    // Macro obligatoria de UVM para registrar la clase en la fábrica
    `uvm_object_utils_begin(fifo_item)
        `uvm_field_int(wr_en, UVM_ALL_ON)
        `uvm_field_int(rd_en, UVM_ALL_ON)
        `uvm_field_int(din,   UVM_ALL_ON)
        `uvm_field_int(dout,  UVM_ALL_ON)
        `uvm_field_int(full,  UVM_ALL_ON)
        `uvm_field_int(empty, UVM_ALL_ON)
    `uvm_object_utils_end

    // Constructor estándar de un objeto UVM
    function new(string name = "fifo_item");
        super.new(name);
    endfunction

    // 2. ESCRIBE AQUÍ TU CONSTRAINT (wr_en != rd_en)
    
	constraint solo_una_operacion {
		wr_en != rd_en;
	}

endclass

//3. FIFO SQUENCER UVM
class fifo_seq_llenar_vaciar extends uvm_sequence #(fifo_item);

    `uvm_object_utils(fifo_seq_llenar_vaciar)

    function new(string name = "fifo_seq_llenar_vaciar");
        super.new(name);
    endfunction

    task body();
        // 1. Ráfaga de 6 escrituras seguidas usando `uvm_do_with(req, { wr_en == 1; })
        repeat (6) begin
            // ESCRIBE AQUÍ LA MACRO `uvm_do_with PARA ESCRIBIR
            
		`uvm_do_with (req, {wr_en == 1;})
	
        end

        // 2. Ráfaga de 6 lecturas seguidas usando `uvm_do_with(req, { rd_en == 1; })
        repeat (6) begin
            // ESCRIBE AQUÍ LA MACRO `uvm_do_with PARA LEER
            
		`uvm_do_with (req, {rd_en == 1; }) 

        end
    endtask

endclass

//4. FIFO DRIVER UVM
class fifo_driver extends uvm_driver #(fifo_item);

    `uvm_component_utils(fifo_driver)

    virtual fifo_if vif;

    function new(string name = "fifo_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    // Fase de construcción: recogemos la interfaz virtual desde la base de datos de UVM
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "No se encontró la interfaz virtual vif")
    endfunction

    // Fase de ejecución continua
    task run_phase(uvm_phase phase);
        forever begin
            seq_item_port.get_next_item(req); // 1. Recoge el paquete de tu secuencia

            @(vif.drv_cb); // 2. Espera al flanco seguro de reloj
            
            // ESCRIBE AQUÍ LAS 3 ASIGNACIONES NO BLOQUEANTES (<=) DESDE 'req' HACIA 'vif.drv_cb'
            // (wr_en, rd_en y din)
        	vif.drv_cb.wr_en	<=	req.wr_en;
		    vif.drv_cb.rd_en	<=	req.rd_en;
		    vif.drv_cb.din		<=	req.din;

            seq_item_port.item_done(); // 3. Avisa a la secuencia de que ya lo envió
        end
    endtask

endclass

//5. FIFO MONITOR UVM
class fifo_monitor extends uvm_monitor;

    `uvm_component_utils(fifo_monitor)

    virtual fifo_if vif;
    uvm_analysis_port #(fifo_item) ap; // Antena para enviar paquetes al Scoreboard y Coverage

    function new(string name = "fifo_monitor", uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "No se encontró la interfaz virtual vif")
    endfunction

    task run_phase(uvm_phase phase);
        fifo_item tr;
        forever begin
            @(posedge vif.clk);
            #2ns; // Esperamos a que el Driver ponga sus señales (#1ns) y el bus esté estable
            tr = fifo_item::type_id::create("tr");

            // ESCRIBE AQUÍ LAS 6 ASIGNACIONES BLOQUEANTES (=) DESDE 'vif' HACIA 'tr'
            // (wr_en, rd_en, din, dout, full, empty)
            	tr.wr_en 	=	vif.wr_en;
		tr.rd_en	=	vif.rd_en;
		tr.din		=	vif.din;
		tr.dout		=	vif.dout;
		tr.full		=	vif.full;
		tr.empty	=	vif.empty;

            ap.write(tr); // Difundimos el paquete capturado por la antena
        end
    endtask

endclass

//6. FIFO SCOREBOARD UVM
class fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fifo_scoreboard)

    // Receptor de análisis (recibe los paquetes que emite el Monitor)
    uvm_analysis_imp #(fifo_item, fifo_scoreboard) item_collected_export;

    bit [7:0] cola[$];

    function new(string name = "fifo_scoreboard", uvm_component parent);
        super.new(name, parent);
        item_collected_export = new("item_collected_export", this);
    endfunction

    // Este método se ejecuta AUTOMÁTICAMENTE cada vez que el Monitor hace ap.write(tr)
    function void write(fifo_item tr);
        bit [7:0] esperado;

        // 1. ESCRIBE AQUÍ LA LÓGICA DE ESCRITURA (si tr.wr_en && !tr.full -> push_back en cola)
        	if (tr.wr_en && !tr.full) begin
			cola.push_back(tr.din);
			`uvm_info("SCB", $sformatf("WRITE: Dato %0d guardado (Elementos en cola: %0d)", tr.din, cola.size()), UVM_LOW);
		end

        // 2. ESCRIBE AQUÍ LA LÓGICA DE LECTURA (si tr.rd_en && !tr.empty -> pop_front y comparar con tr.dout)
        // Usa `uvm_error("SCB", "Fallo de lectura") si no coinciden
        	if(tr.rd_en && !tr.empty) begin
			esperado = cola.pop_front();
			if (tr.dout != esperado) begin
				`uvm_error("SCB", $sformatf("FALLO: Esperado=%0d, Leído=%0d", esperado, tr.dout));
			end 
			else begin 
				`uvm_info("SCB", $sformatf("READ OK: Dato %0d verificado correctamente", tr.dout), UVM_LOW);
			end 
			
		end
	endfunction

endclass 

// 7. FIFO COVERAGE
class fifo_coverage extends uvm_subscriber #(fifo_item);
    `uvm_component_utils(fifo_coverage)
    
    fifo_item tr;

    // Definimos el grupo de cobertura
    covergroup cg_fifo;
        cp_wr    : coverpoint tr.wr_en;
        cp_rd    : coverpoint tr.rd_en;
        cp_full  : coverpoint tr.full;
        cp_empty : coverpoint tr.empty;

        // 1. ESCRIBE AQUÍ UN CROSS ENTRE cp_wr Y cp_full
        Cruce_cp_wr_y_cp_full: cross cp_wr, cp_full;
        // 2. ESCRIBE AQUÍ UN CROSS ENTRE cp_rd Y cp_empty
        Cruce_cp_rd_y_cp_empty: cross cp_rd, cp_empty;
    endgroup

    function new(string name = "fifo_coverage", uvm_component parent);
        super.new(name, parent);
        cg_fifo = new();
    endfunction

    function void write(fifo_item t);
        this.tr = t;
        cg_fifo.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("COBERTURA FUNCIONAL UVM: %0.2f %%", cg_fifo.get_inst_coverage()), UVM_LOW)
    endfunction
endclass

//8. FIFO ENV UVM
class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    // 1. DECLARA AQUÍ LOS 5 COMPONENTES DEL ENTORNO:
    // (fifo_driver drv, uvm_sequencer #(fifo_item) sqr, fifo_monitor mon, fifo_scoreboard scb, fifo_coverage cov)
    	fifo_driver 	drv;
	uvm_sequencer#(fifo_item)	sqr;
	fifo_monitor	mon;
	fifo_scoreboard	scb;
	fifo_coverage 	cov;

    function new(string name = "fifo_env", uvm_component parent);
        super.new(name, parent);
    endfunction

    // 2. FASE DE CONSTRUCCIÓN: Crea cada uno de los 5 componentes con ::type_id::create("nombre", this)
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv	= fifo_driver::type_id::create("Driver", this);
	sqr	= uvm_sequencer#(fifo_item)::type_id::create("Sequencer", this);
	mon	= fifo_monitor::type_id::create("Monitor", this);
	scb	= fifo_scoreboard::type_id::create("scb", this);
	cov	= fifo_coverage::type_id::create("Coverage", this);  
    endfunction

    // 3. FASE DE CONEXIÓN: Conecta los 3 puertos TLM (Driver<->Sequencer, Monitor->Scoreboard, Monitor->Coverage)
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
	mon.ap.connect(scb.item_collected_export);
	mon.ap.connect(cov.analysis_export);

    endfunction

endclass

//9. FIFO TEST UVM
class fifo_test extends uvm_test;
    `uvm_component_utils(fifo_test)

    fifo_env env;

    function new(string name = "fifo_test", uvm_component parent);
        super.new(name, parent);
    endfunction

    // 1. FASE DE CONSTRUCCIÓN: Crea 'env' usando la fábrica
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env	= fifo_env::type_id::create("env",this);
    endfunction

    // 2. FASE DE EJECUCIÓN: Levanta objeción, crea 'seq', arráncala en 'env.sqr' y baja objeción
    task run_phase(uvm_phase phase);
        fifo_seq_llenar_vaciar seq;
        phase.raise_objection(this);
	
        #25;
        // ESCRIBE AQUÍ LAS 2 LÍNEAS PARA CREAR 'seq' Y ARRANCARLA EN 'env.sqr'
        seq	= fifo_seq_llenar_vaciar::type_id::create("seq");
	seq.start(env.sqr);

        #20;
        phase.drop_objection(this);
    endtask

endclass




// FIFO MODULE
module tb_fifo_uvm;

    logic clk = 0;
    always #5 clk = ~clk; // Reloj de 10ns de periodo

    fifo_if intf(clk); // Instanciamos la interfaz

    // Conectamos el chip DUT a la interfaz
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

    fifo_driver      drv;
    fifo_monitor     mon;
    fifo_scoreboard  scb;   

    initial begin
        
        // Reseteamos el chip al principio
        intf.rst_n = 0;
        #20;
        intf.rst_n = 1;

        end
    initial begin
        uvm_config_db#(virtual fifo_if)::set(null, "*", "vif", intf);
        run_test("fifo_test");
    end
endmodule

