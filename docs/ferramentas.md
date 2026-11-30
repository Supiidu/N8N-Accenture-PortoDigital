# Ferramentas especializadas

Cada workflow incorpora uma Code Tool em JavaScript, sem dependências de banco, APIs externas ou bibliotecas. Os dados fornecidos pelo usuário ou Orquestrador são a única entrada dos cálculos. O Apresentador utiliza AI Agent com sua ferramenta de checagem; não tem memória para evitar reaproveitar decisões antigas.

| Agente | Ferramenta | Escopo |
| --- | --- | --- |
| orquestrador | `validar_plano` | Verifica limites de orçamento (incluindo reserva), área do terreno e prazo. Não comprova viabilidade técnica. |
| urbanista | `analisar_uso_do_solo` | Calcula áreas exclusivas, percentuais e área livre. Não comprova zoneamento legal ou sobreposição espacial. |
| economista-urbano | `simular_orcamento` | Soma custos de implantação sem IDs duplicados, calcula contingência sobre implantação e cenários de variação de custos. |
| engenheiro-infra | `analisar_quantitativos` | Calcula área, volume geométrico preliminar e quantidade com margem de perdas. Não dimensiona redes nem valida segurança. |
| especialista-mobilidade | `analisar_acessibilidade` | Calcula tempo teórico de percurso e cobertura de famílias. Requer distância, velocidade e população informadas; não consulta mapas. |
| ambientalista | `calcular_impacto_ambiental` | Calcula proporção permeável e captação pluvial potencial com parâmetros fornecidos. Não estima redução de enchente. |
| apresentador-projeto | `validar_relatorio` | Confere se os oito tópicos do relatório receberam conteúdo e indica lacunas. Não verifica veracidade nem aprova decisões. |
| sociologo-urbano | `analisar_impacto_social` | Calcula cobertura de famílias únicas atendidas e proporção em risco de deslocamento; não infere indivíduos nem dados demográficos. |

## Exemplos de entrada

Valores exclusivamente ilustrativos.

### validar_plano

```json
{
  "orcamento_brl": 8000000,
  "reserva_brl": 800000,
  "custos": [
    {
      "id": "obra-1",
      "valor_brl": 5000000
    }
  ],
  "area_disponivel_m2": 2000,
  "usos": [
    {
      "id": "parque",
      "area_m2": 1200
    }
  ],
  "prazo_limite_meses": 24,
  "prazo_planejado_meses": 20
}
```

### analisar_uso_do_solo

```json
{
  "area_total_m2": 2000,
  "usos": [
    {
      "id": "parque",
      "area_m2": 1200
    },
    {
      "id": "centro",
      "area_m2": 500
    },
    {
      "id": "circulacao",
      "area_m2": 300
    }
  ]
}
```

### simular_orcamento

```json
{
  "orcamento_brl": 8000000,
  "contingencia_pct": 10,
  "variacao_pct": 15,
  "itens": [
    {
      "id": "drenagem",
      "valor_brl": 4000000
    },
    {
      "id": "praca",
      "valor_brl": 2000000
    }
  ]
}
```

### analisar_quantitativos

```json
{
  "comprimento_m": 100,
  "largura_m": 2,
  "espessura_m": 0.15,
  "perdas_pct": 10
}
```

### analisar_acessibilidade

```json
{
  "distancia_m": 600,
  "velocidade_kmh": 4,
  "familias_total": 300,
  "familias_atendidas": 180
}
```

### calcular_impacto_ambiental

```json
{
  "area_total_m2": 2000,
  "area_permeavel_m2": 1200,
  "area_captacao_m2": 500,
  "precipitacao_mm": 50,
  "coeficiente_captacao": 0.8
}
```

### validar_relatorio

```json
{
  "diagnostico": "Texto recebido",
  "intervencoes": "Texto recebido",
  "terreno": "Texto recebido",
  "inclusao": "Texto recebido",
  "orcamento": "",
  "cronograma": "",
  "indicadores": "",
  "riscos": ""
}
```

### analisar_impacto_social

```json
{
  "familias_total": 300,
  "familias_beneficiadas": 240,
  "familias_em_risco": 30
}
```

## Validação

As funções JavaScript foram exercitadas com um exemplo válido e um inválido por ferramenta fora do n8n. O runtime de Code Tool, task runners, chamadas dos modelos e fluxo HTTP ainda devem ser testados na instância real. Os exemplos não representam resultados observados de uma reunião.
