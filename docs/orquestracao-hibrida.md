# Orquestração Híbrida — CityVision AI (Etapa 4)

## Separação de Responsabilidades
- **Controle determinístico (n8n + PostgreSQL):**
  - `Registrar Início Reunião` cria/atualiza o registro em `cityvision.meetings`, controla o incremento de `rodada_atual` (limitado deterministicamente a `BETWEEN 1 AND 5`) e recupera o histórico auditado de `cityvision.agent_calls`.
  - `Controlador de Estado Híbrido` classifica o modo do turno (`apresentacao`, `planejamento` ou `revisao`) e injeta o estado exato da máquina de estados antes de acionar o LLM.
  - `validar_plano` e `Normalizar resposta` (no Apresentador) bloqueiam aprovações fora dos limites ou relatórios incompletos.
- **Deliberação semântica (LLM Orquestrador):**
  - Interpreta o briefing, sintetiza divergências entre especialistas e redige perguntas focadas para cada rodada.

## Decisão: Webhooks HTTP Locais vs. Sub-workflows
Mantivemos chamadas HTTP locais (`http://127.0.0.1:5678/webhook/cityvision/*`) nas ferramentas do Orquestrador em vez de `Execute Sub-workflow` pelos seguintes motivos técnicos:
1. **Concorrência na Rodada 1:** ferramentas HTTP permitem que o agente dispare múltiplos especialistas em paralelo no mesmo turno.
2. **Desacoplamento e contratos explícitos:** cada especialista valida sua entrada (`Normalizar entrada`), aplica o Contrato v2 (`Normalizar resposta`) e grava sua própria linha em `cityvision.agent_calls` de forma independente.
