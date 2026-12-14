# FIFO síncrona de 4 registros: Verificación funcional (SystemVerilog y UVM 1.2)
Verificación dirigida de una memoria FIFO síncrona de 4 registros desarrollado en SystemVerilog y UVM 1.2, simulado en AMD Vivado XSim alcanzando 100% de cobertura funcional. 


## Diagrama de clases 
```mermaid
graph LR
    subgraph UVM_Test [UVM Test]
        subgraph UVM_Env [UVM Env]
            SEQ[UVM Sequence] --> SQR[UVM Sequencer]
            SQR --> DRV[UVM Driver]
            MON[UVM Monitor] -->|ap.write| SCB[UVM Scoreboard]
            MON -->|ap.write| COV[UVM Subscriber]
        end
    end
    DRV --> INTF[Interface + SVA]
    INTF <--> DUT((DUT: FIFO))
    INTF --> MON

```

## Plan y casos limite
Situaciones consideradas:
- Cobertura funcional 
- Memoria completa(full) y memoria vacía(empty) no estén activos de manera simultanea
- Escribir(wr_en) y leer(rd_en) no estén activos de manera simultanea
- Escribir con full ==1 y leer con empty ==1

## Resultados obtenidos
### Logs de consola
`````
uvm_test_top.env.scb [SCB] WRITE: Dato 8 guardado (Elementos en cola: 1)
uvm_test_top.env.scb [SCB] WRITE: Dato 152 guardado (Elementos en cola: 2)
uvm_test_top.env.scb [SCB] WRITE: Dato 20 guardado (Elementos en cola: 3)
uvm_test_top.env.scb [SCB] WRITE: Dato 190 guardado (Elementos en cola: 4)
uvm_test_top.env.scb [SCB] READ OK: Dato 8 verificado correctamente
uvm_test_top.env.scb [SCB] READ OK: Dato 152 verificado correctamente
uvm_test_top.env.scb [SCB] READ OK: Dato 20 verificado correctamente
uvm_test_top.env.scb [SCB] READ OK: Dato 190 verificado correctamente
reporter [TEST_DONE] 'run' phase is ready to proceed to the 'extract' phase
uvm_test_top.env.Coverage [COV] COBERTURA FUNCIONAL UVM: 100.00 %
--- UVM Report Summary ---

** Report counts by severity
UVM_INFO :   13
UVM_WARNING :    0
UVM_ERROR :    0
UVM_FATAL :    0
** Report counts by id
[COV]     1
[RNTST]     1
[SCB]     8
[TEST_DONE]     1
[UVM/COMP/NAMECHECK]     1
[UVM/RELNOTES]     1

$finish called at time : 165 ns
`````
### FIFO Waveform 
![FIFO Waveform UVM](../docs/Waveform_fifo_uvm.png)


