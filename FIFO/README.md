# Verificación: memoria FIFO en SystemVerilog y UVM
Verificación de una memoria de 4 registros FIFO en SystemVerilog puro y migrado al estándar industrial UVM 1.2, alcanzándose una cobertura del 100% en ambos test.

| Versión | Metodología | Directorio | Cobertura |
| :--- | :--- | :--- | :--- |
| SystemVerilog | OOP | [tb_sv/](./tb_sv/README.md) | 100% |
| UVM 1.2 | UVM | [tb_uvm/](./tb_uvm/README.md) | 100% |

```text
FIFO/
├── rtl/
│   └── mi_fifo.sv
├── tb_sv/
│   ├── tb_fifo.sv
│   └── README.md
├── tb_uvm/
│   ├── tb_fifo_uvm.sv
│   └── README.md
└── docs/
    ├── Waveform_fifo_sv.png
    └── Waveform_fifo_uvm.png
```

### Cómo simular en Vivado
- Añadir `rtl/mi_fifo.sv` como Design Source.
- Añadir `tb_sv/tb_fifo.sv` o `tb_uvm/tb_fifo_uvm.sv` como Simulation Source.
- En el caso de UVM añadir en los ajustes `"-L uvm"` en `"xvlog"` y `"xelab"` para ejecutar la simulación correctamente.
- Lanzar la simulación en `"Run Simulation ; Run Behavioral Simulation"`.

