# Benchmark de Latência e Otimização — CityVision AI (Etapa 5)

## Cenário Medido
Execução da Rodada 1 (`fase: "analise"`) para os 5 especialistas técnicos iniciais (`urbanista`, `engenheiro_infra`, `especialista_mobilidade`, `ambientalista`, `sociologo_urbano`) sobre o briefing de referência (terreno de 2.000 m², orçamento R$ 8.000.000, prazo 24 meses).

## Resultados Comparativos

| Modo de Execução | Tempo Total (Parede) | Redução de Latência | Speedup |
| :--- | :---: | :---: | :---: |
| Sequencial (1 especialista por vez) | 40.630 ms (40,63 s) | — | 1,00x |
| Concorrente (5 especialistas em paralelo) | 9.089 ms (9,09 s) | **-77,6%** | **4,47x** |

### Latência Individual por Especialista (Execução Concorrente)
- `ambientalista`: 6.388 ms
- `sociologo_urbano`: 6.976 ms
- `urbanista`: 8.158 ms
- `especialista_mobilidade`: 8.496 ms
- `engenheiro_infra`: 9.088 ms

## Otimizações Aplicadas
1. **Paralelismo na Rodada 1:** o prompt do Orquestrador foi ajustado para disparar os 5 especialistas técnicos simultaneamente no mesmo turno de ferramentas antes de consultar o Economista Urbano.
2. **Correção do nó `Respond to Webhook`:** garantido o retorno íntegro do envelope JSON v2 (`schemaVersion: 2`) mesmo em chamadas diretas sem `meetingId`.
