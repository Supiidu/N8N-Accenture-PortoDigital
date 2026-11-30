# Teste local — padronização CityVision AI

Esta branch é um ambiente de teste, não uma versão validada para distribuição. Os oito IDs originais foram preservados; a importação CLI pode sobrescrever as versões locais. Faça um backup atualizado antes de importar. Os JSONs são exportados inativos.

## Credenciais

- Todos os nós Modelo IA / OpenAI Chat Model referenciam a credencial de NVIDIA NIM já utilizada pelo Economista (`OpenAI account 2`, ID `2HBEmSTyPTEO70Jz`). Base URL: `https://integrate.api.nvidia.com/v1`; Responses API desativada. Confira a credencial local e selecione-a se o ID for diferente.
- Para testes estritamente locais, os sete Webhooks e as sete ferramentas HTTP do Orquestrador usam Authentication: None. Não é necessário criar CityVision Token ou enviar cabeçalho de autenticação. Antes de ativar os workflows, encerre túneis públicos (ngrok, Cloudflare), bloqueie acesso externo à porta 5678 e confirme que a interface é acessível somente por localhost ou rede privada controlada. Restaure autenticação e HTTPS antes de qualquer exposição externa.
- As ferramentas HTTP apontam para `http://127.0.0.1:5678/webhook/cityvision/...`, supondo que todos os workflows rodam na mesma instância do n8n. Em ambientes distribuídos, troque as URLs e configure autenticação por máquina.

## Contrato de entrada e saída

POST JSON:

```json
{
  "sessionId": "teste-01",
  "rodada": 1,
  "fase": "analise",
  "pergunta": "Analise a proposta de revitalização.",
  "contexto": {},
  "propostas_anteriores": []
}
```

Campos opcionais: contexto e propostas_anteriores; mensagem é aceita como alias de pergunta. Sem sessionId, a execução recebe uma chave exclusiva; use a mesma sessão apenas dentro de uma reunião. Rodada é normalizada para 1–3. A resposta contém agente, responsavel, sessionId, rodada, fase, status, resposta e output. Perguntas vazias recebem HTTP 400; erros do próprio modelo podem interromper o workflow e são tratados como falhas pelo Orquestrador.

| Agente | Path de produção |
| --- | --- |
| Urbanista | /webhook/cityvision/urbanista |
| Economista | /webhook/cityvision/economista |
| Infraestrutura | /webhook/cityvision/infraestrutura |
| Mobilidade | /webhook/cityvision/mobilidade |
| Ambientalista | /webhook/cityvision/ambientalista |
| Apresentador | /webhook/cityvision/apresentador |
| Socióloga | /webhook/cityvision/sociologo |

## Testes de aceitação

1. Confirme os modelos, credenciais e os paths dos sete agentes antes de publicar. Publique cada especialista; mantenha o Orquestrador inativo durante os testes individuais.
2. Envie uma pergunta curta para cada agente; verifique HTTP 200, identificador correto e resposta não vazia. Envie uma pergunta vazia e confirme HTTP 400 sem chamada de LLM. Repita duas perguntas com a mesma sessão e depois com outra; confirme que não há mistura de memória.
3. Confira a execução do Calculator e da Code Tool específica em uma pergunta quantitativa com dados completos. Use os [exemplos das ferramentas](ferramentas.md), incluindo entradas inválidas. Para o Apresentador, solicite a entrega com tópicos ausentes e confirme o registro das lacunas. Verifique se o task runner de JavaScript está operacional.
4. Teste o Orquestrador no chat: solicite a apresentação da equipe; depois envie o [briefing de Vila Esperança](../examples/vila-esperanca.md). Verifique no histórico as chamadas HTTP, o tratamento de erros, as rodadas e a consolidação.
5. Valide os totais, a contingência e o prazo; registre evidências da execução. Só depois considere merge na main e configuração distribuída.

## Limitações

Simple Memory não deve ser usada em queue mode; para múltiplos workers, substitua por memória persistente compartilhada. A orquestração ainda é guiada por prompt e limite de iterações, não por um loop determinístico; a saída dos especialistas é texto dentro de um contrato JSON, sem parser estruturado de propostas. A compatibilidade de tool calling e os limites de taxa do NVIDIA NIM precisam de teste real. Não exponha webhooks sem autenticação à internet; esta configuração destina-se exclusivamente a testes locais isolados.

## Timeout e retomada de testes

As sete ferramentas HTTP do Orquestrador aguardam até 600 segundos por chamada, com retry do nó desativado. Após timeout ou conexão abortada, não repita a chamada automaticamente: a execução remota pode continuar. As regras de novas tentativas e de concisão são orientadas por prompt, não por controle determinístico. Antes de retestar, encerre execuções pendentes e inicie uma nova sessão de chat. Verifique também os limites globais de execução, do modelo e de eventual proxy; o timeout HTTP não os modifica.
