# FIFO síncrona de 4 registros: Verificación funcional (SystemVerilog)
Verificación dirigida de una memoria FIFO síncrona de 4 registros desarrollado en SystemVerilog, simulado en AMD Vivado XSim alcanzando 100% de cobertura funcional. 


## Diagrama de clases 
```mermaid
graph LR
A[Sequence] --> B[Driver]
B --> F[Interface + SVA]
F <--> D((DUT: FIFO))
F --> C[Monitor]
C --> E[Scoreboard]
C --> G[Coverage]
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
	[SCB] READ OK: Dato 250 verificado correctamente
	[SCB] WRITE: Dato 152 guardado (Elementos en cola: 2)
	[SCB] READ OK: Dato 202 verificado correctamente
	[SCB] READ OK: Dato 152 verificado correctamente
	[SCB] WRITE: Dato 207 guardado (Elementos en cola: 1)
	[SCB] READ OK: Dato 207 verificado correctamente
	[SCB] WRITE: Dato 172 guardado (Elementos en cola: 1)
	[SCB] WRITE: Dato 120 guardado (Elementos en cola: 2)
	[SCB] WRITE: Dato 68 guardado (Elementos en cola: 3)
	[SCB] WRITE: Dato 100 guardado (Elementos en cola: 4)
	[SCB] READ OK: Dato 172 verificado correctamente
	[SCB] WRITE: Dato 170 guardado (Elementos en cola: 4)
	[SCB] READ OK: Dato 120 verificado correctamente
	[SCB] WRITE: Dato 84 guardado (Elementos en cola: 4)
	[SCB] READ OK: Dato 68 verificado correctamente
	[SCB] READ OK: Dato 100 verificado correctamente
	[SCB] READ OK: Dato 170 verificado correctamente
	[SCB] READ OK: Dato 84 verificado correctamente
	========================================
	COBERTURA FUNCIONAL ALCANZADA: 100.00 %
	========================================
`````
### FIFO Waveform 
![FIFO Waveform SystemVerilog](../docs/Waveform_fifo_sv.png)

	

