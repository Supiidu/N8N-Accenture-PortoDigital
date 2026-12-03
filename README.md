# CityVision AI

![n8n](https://img.shields.io/badge/n8n-Orquestra%C3%A7%C3%A3o_H%C3%ADbrida-EA4B71?logo=n8n&logoColor=white)
![PostgreSQL 16](https://img.shields.io/badge/PostgreSQL-16--alpine-4169E1?logo=postgresql&logoColor=white)
![NVIDIA NIM](https://img.shields.io/badge/NVIDIA_NIM-Nemotron_3-76B900?logo=nvidia&logoColor=white)
![Contrato JSON v2](https://img.shields.io/badge/Schema-Contrato_JSON_v2-0A7EA4)

A **CityVision AI** é uma plataforma multiagente de deliberação técnica construída no **n8n**, com estado transacional, auditoria e base de conhecimento normativa em **PostgreSQL 16**, projetada para apoiar o planejamento e a revitalização urbana sustentável. O sistema simula uma consultoria multidisciplinar composta por **8 workflows ativos** — um **Orquestrador** e sete agentes especializados — que analisam cenários urbanos complexos, debatem conflitos socioespaciais, validam restrições físicas e orçamentárias de forma determinística e consolidam planos integrados auditáveis.

Desenvolvido na residência tecnológica **Accenture & Porto Digital**, o projeto combina deliberação semântica via LLMs (família **NVIDIA Nemotron 3**) com guardrails determinísticos em JavaScript e SQL, impedindo aprovações fora de teto orçamentário, dupla contagem de intervenções ou entregas incompletas. As saídas constituem subsídios estruturados para simulação acadêmica e planejamento preliminar, não substituindo projetos executivos ou laudos técnicos de campo.

---

## Sumário

- [Principais recursos](#principais-recursos)
- [Stack tecnológica e modelos](#stack-tecnológica-e-modelos)
- [Instalação](#instalação-automatizada-recomendada)
- [Arquitetura e orquestração híbrida](#arquitetura-e-orquestração-híbrida)
  - [Fluxo do Orquestrador e deliberação em rodadas](#fluxo-do-orquestrador-e-deliberação-em-rodadas)
  - [Pipeline padronizado dos especialistas](#pipeline-padronizado-dos-especialistas)
  - [Pilares da coordenação híbrida](#pilares-da-coordenação-híbrida)
- [Agentes, workflows e ferramentas](#agentes-workflows-e-ferramentas)
- [Persistência SQL e base de conhecimento](#persistência-sql-e-base-de-conhecimento)
  - [Modelo de dados e isolamento](#modelo-de-dados-e-isolamento)
  - [Base de conhecimento normativa e técnica (28 referências)](#base-de-conhecimento-normativa-e-técnica-28-referências)
- [Cenários, roteiro e evidências de funcionamento](#cenários-roteiro-e-evidências-de-funcionamento)
  - [Briefings disponíveis no repositório](#briefings-disponíveis-no-repositório)
  - [Estudo de caso validado: Antigo Pátio Ferroviário Santa Luzia](#estudo-de-caso-validado-antigo-pátio-ferroviário-santa-luzia)
  - [Benchmark de concorrência e testes automatizados](#benchmark-de-concorrência-e-testes-automatizados)
- [Pré-requisitos e instalação local](#pré-requisitos-e-instalação-local)
- [Como executar e testar](#como-executar-e-testar)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Reflexões técnicas do projeto (Entrega Final)](#reflexões-técnicas-do-projeto-entrega-final)
- [Solução de problemas e operação](#solução-de-problemas-e-operação)
- [Integrantes](#integrantes)

---

## Principais recursos

- **8 Workflows Ativos e Padronizados (`01` a `08`):** orquestrador central com entrada dupla (Chat nativo do n8n e API REST `POST /webhook/cityvision/orquestrador`) integrado a sete especialistas independentes via webhooks HTTP locais.
- **Orquestração Híbrida (Determinística + Semântica):** máquina de estados em PostgreSQL + JavaScript (`Controlador de Estado Híbrido`) que classifica o turno (`apresentacao`, `planejamento` ou `revisao`) e impõe **limite determinístico de até 5 rodadas** por reunião.
- **Execução Paralela na Rodada 1:** disparo concorrente dos 5 especialistas técnicos iniciais no mesmo turno, reduzindo o tempo de parede da Rodada 1 em **77,6%** (speedup de **4,47x**).
- **Contrato Estruturado JSON v2 (`schemaVersion: 2`):** validação pós-LLM em todos os especialistas (`buildResponseV2`), isolando a análise textual do bloco estruturado `<<<DADOS_JSON>>>` com propostas, custos rastreados, conflitos, indicadores e pendências.
- **Bloqueio Quantitativo e Auditoria de Entrega:** ferramenta `validar_plano` no Orquestrador (orçamento, reserva, área e prazo sem IDs duplicados) combinada à checagem determinística dos **8 tópicos obrigatórios** no Apresentador (`validar_relatorio` + `validateDeliveryReport`).
- **Persistência Transacional e RAG Técnico em PostgreSQL 16:** auditoria completa em `cityvision.meetings` e `cityvision.agent_calls`, além de consulta em tempo real a **28 referências técnicas, legais e paramétricas** (`cityvision.knowledge_refs` com busca textual GIN em português).

---

## Stack tecnológica e modelos

- **Orquestração e Agentes:** [n8n](https://n8n.io/) (`@n8n/n8n-nodes-langchain.agent`, `httpRequestTool`, `toolCode`, `toolCalculator`, `toolThink`, `postgresTool` e `memoryBufferWindow`).
- **Inferência de LLMs:** [NVIDIA NIM](https://build.nvidia.com/) via API compatível com OpenAI (`https://integrate.api.nvidia.com/v1`, *Responses API* desativada):
  - `nvidia/nemotron-3-ultra-550b-a55b` — alocado nos agentes de síntese multiagente e consolidação financeira (**Orquestrador** e **Economista Urbano**).
  - `nvidia/nemotron-3.5-bolt-e4b` — alocado nos seis especialistas setoriais e de comunicação para baixa latência em chamadas paralelas (**Urbanista**, **Engenheira de Infraestrutura**, **Especialista em Mobilidade**, **Ambientalista**, **Apresentador de Projeto** e **Socióloga Urbana**).
- **Banco de Dados e Busca Normativa:** **PostgreSQL 16** (`postgres:16-alpine`) dedicado em rede Docker isolada (`postgres-cityvision`), com índices `GIN(to_tsvector('portuguese', ...))` e JSONB.
- **Validação e Testes Locais:** **Node.js** (scripts em [scripts/](scripts/) para testes unitários do Contrato v2, validação aritmética de planos e *smoke test* E2E dos 7 especialistas) e [JSON Schema Draft 2020-12](schemas/agent-response-v2.json).
- **Painel Analítico de Resultados (`app/`):** interface web **somente leitura** em **React 18 + Vite + Tailwind CSS + Lucide Icons** (`app/client`, Design System *Polaris Soft*) servida por API **Node.js + Express + `pg`** (`app/server`) conectada ao PostgreSQL em sessão `transaction_read_only=on`.

---
### Instalação automatizada (recomendada)

Os scripts `setup.sh` (Linux/macOS) e `setup.ps1` (Windows PowerShell) automatizam toda a subida local do ambiente:

- Verificam o Docker e o Docker Compose (e tentam instalar/iniciar automaticamente o Docker no Linux ou o Docker Desktop no Windows caso não estejam presentes).
- Geram o `.env.cityvision` (a partir de `infrastructure/postgres/.env.cityvision.example`) e o `docker-compose.yml` unificado (`postgres:16-alpine` + `n8n`).
- Criam a role restrita `cityvision_app`, aplicam as migrações SQL em ordem (`001` a `003`), concedem permissões no schema `cityvision` e carregam as 28 normas da base de conhecimento (`database/seeds/`).
- Importam os workflows de `workflows/` diretamente para o n8n.

**1. Clone o repositório e entre na pasta:**

```bash
git clone [https://github.com/Supiidu/N8N-Accenture-PortoDigital.git](https://github.com/Supiidu/N8N-Accenture-PortoDigital.git)
cd N8N-Accenture-PortoDigital
```

**2. Execute o script correspondente ao seu sistema:**

* **Linux / macOS:**
```bash
chmod +x setup.sh
./setup.sh
```

* **Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```
*(Se for a primeira instalação do Docker Desktop no Windows, reinicie o computador quando solicitado e rode o comando novamente).*

**3. Passos finais na interface do n8n (`http://127.0.0.1:5678`):**
1. Configure a credencial **OpenAI API (NVIDIA NIM)**: Base URL `https://integrate.api.nvidia.com/v1`, sua chave de API NVIDIA NIM e opção *Responses API* desativada.
2. Configure a credencial **Postgres (`CityVision Postgres App`)**: Host `postgres-cityvision`, Porta `5432`, Banco `cityvision`, Usuário `cityvision_app` e a senha definida na variável `CITYVISION_APP_PASSWORD` dentro do arquivo `.env.cityvision` (por padrão, `TROCAR_SENHA_APP` caso você não tenha editado o arquivo antes de rodar o script).
3. Vincule as credenciais nos workflows importados e ative os especialistas (`02` a `08`) antes de testar o Orquestrador (`01`).

---

## Arquitetura e orquestração híbrida

### Fluxo do Orquestrador e deliberação em rodadas

O workflow [01 - Paulo - Orquestrador.json](workflows/01%20-%20Paulo%20-%20Orquestrador.json) separa o controle de estado (gerenciado deterministicamente por PostgreSQL e código JavaScript) da mediação semântica conduzida pelo LLM:

```mermaid
flowchart TD
    Chat["Chat Trigger (n8n)"] --> RegIni["Registrar Início Reunião (PostgreSQL)"]
    Api["POST /webhook/cityvision/orquestrador"] --> NormOrq["Normalizar Webhook Orq"] --> RegIni

    RegIni --> Ctrl["Controlador de Estado Híbrido (Modo e Rodada 1..5)"]
    Ctrl --> Orq["Agente ORQUESTRADOR (Nemotron-3 Ultra 550B)"]

    Mem["Simple Memory (janela = 6)"] -.-> Orq
    ToolsOrq["Think + Calculator + validar_plano"] -.-> Orq

    subgraph R1["Rodada 1: Análise Técnica em Paralelo (HTTP POST)"]
        U["02 Urbanista"]
        I["04 Engenheira de Infraestrutura"]
        M["05 Especialista em Mobilidade"]
        A["06 Ambientalista"]
        S["08 Socióloga Urbana"]
    end

    Orq <-->|"Disparo simultâneo (fase: analise)"| R1
    Orq <-->|"Consolidação CAPEX/OPEX e Rodadas 2..5"| E["03 Economista Urbano (Nemotron-3 Ultra 550B)"]
    Orq <-->|"Entrega auditada (8 tópicos)"| P["07 Apresentador de Projeto (Stateless)"]

    Orq --> RegFim["Registrar Fim Reunião (status: validada | condicionada)"]
    RegFim --> RespOrq["Responder Webhook Orq / Saída do Chat"]
```

### Pipeline padronizado dos especialistas

Cada workflow especialista (`02` a `08`) expõe um endpoint HTTP independente, valida a carga recebida antes de acionar o modelo, consulta a base normativa PostgreSQL (`cityvision.knowledge_refs`), executa sua ferramenta quantitativa dedicada em JavaScript, empacota a resposta no **Contrato JSON v2** e grava sua própria trilha de auditoria em `cityvision.agent_calls`:

```mermaid
flowchart LR
    W["Webhook POST (/webhook/cityvision/*)"] --> NE["Normalizar entrada (sessionId, rodada 1..5, fase)"]
    NE --> IV{"Entrada válida?"}
    IV -->|"Não (pergunta vazia)"| E400["Resposta inválida (HTTP 400 sem LLM)"] --> RW["Respond to Webhook"]
    IV -->|"Sim"| AG["Agente IA (Nemotron)"]

    KB["consultar_base_tecnica (PostgreSQL knowledge_refs)"] -.-> AG
    CT["Code Tool Especializada + Calculator"] -.-> AG
    MM["Memória da reunião (02..06 e 08, janela = 6)"] -.-> AG

    AG --> NR["Normalizar resposta (buildResponseV2 + Auditoria)"]
    NR --> SQL["Registrar Chamada SQL (cityvision.agent_calls)"]
    SQL --> RW
```

> [!NOTE]
> O workflow [05 - Expedito - Especialista em mobilidade.json](workflows/05%20-%20Expedito%20-%20Especialista%20em%20mobilidade.json) preserva adicionalmente gatilhos auxiliares de `Chat (teste)` e `Execute Workflow Trigger` para depuração isolada. Já o [07 - Antonio - Apesentador de Projeto.json](workflows/07%20-%20Antonio%20-%20Apesentador%20de%20Projeto.json) opera intencionalmente **sem nó de memória (`stateless`)**, garantindo que nenhuma decisão de reuniões anteriores vaze para o relatório final.

### Pilares da coordenação híbrida

1. **Contrato JSON v2 (`schemaVersion: 2`):** documentado em [schemas/agent-response-v2.json](schemas/agent-response-v2.json) e implementado em [scripts/validate-response-v2.js](scripts/validate-response-v2.js). Nas fases `analise`, `deliberacao`, `revisao` e `consolidacao`, todo especialista anexa um bloco delimitado por `<<<DADOS_JSON>>>` e `<<<FIM_DADOS_JSON>>>`. O nó `Normalizar resposta` remove o bloco do texto público e valida deterministicamente:
   - `propostas`: IDs únicos por resposta, `prioridade` (`alta | media | baixa`), `area_m2`, `capex_brl`, `opex_anual_brl` (`null` quando desconhecido, nunca `0` artificial) e `origem_custo` restrita a `fornecido | hipotese | estimativa | verificado | a_medir` (exigindo `referencia` preenchida sempre que `verificado`).
   - `conflitos`, `indicadores` (com `baseline`, `meta`, `unidade` e `origem` auditada) e `pendencias`.
   - `validacao`: `{ valido, obrigatorio, erros }` — qualquer violação estrutural marca `validacao.valido = false` e impede aprovação incondicional pelo Orquestrador.
2. **Execução Paralela na Rodada 1:** o Orquestrador utiliza ferramentas `httpRequestTool` apontando para `http://127.0.0.1:5678/webhook/cityvision/*` (em vez de sub-workflows bloqueantes), disparando simultaneamente Urbanista, Infraestrutura, Mobilidade, Ambientalista e Socióloga Urbana na abertura do planejamento antes de acionar o Economista Urbano ([docs/orquestracao-hibrida.md](docs/orquestracao-hibrida.md)).
3. **Limite Determinístico de até 5 Rodadas:** o nó `Registrar Início Reunião` aplica `LEAST(5, cityvision.meetings.rodada_atual + 1)` apoiado pela constraint `CHECK (rodada_atual BETWEEN 1 AND 5)` no PostgreSQL ([database/migrations/002_max_rounds_5.sql](database/migrations/002_max_rounds_5.sql)). Ao atingir a 5ª rodada, o `Controlador de Estado Híbrido` injeta `ALERTA_LIMITE_RODADAS`, forçando consolidação imediata sem abrir novo ciclo de consultas.
4. **Validador Quantitativo Determinístico (`validar_plano`):** antes de acionar a entrega, o Orquestrador executa obrigatoriamente a *Code Tool* `validar_plano` ([scripts/validate-plan.js](scripts/validate-plan.js)), que rejeita IDs duplicados e calcula `saldo_brl = orcamento_brl - custos - reserva_brl`, `area_restante_m2 = area_disponivel_m2 - usos` e `folga_meses = prazo_limite_meses - prazo_planejado_meses`. Se qualquer limite for violado (`aprovado: false`), o plano é rebaixado para **proposta condicionada à revisão**.
5. **Auditoria dos 8 Tópicos Obrigatórios no Apresentador:** na fase `entrega`, o Apresentador confere previamente o preenchimento com a ferramenta `validar_relatorio` e, após a geração do texto, o nó `Normalizar resposta` executa `validateDeliveryReport` via expressões regulares normalizadas sobre os 8 eixos exigidos: `diagnostico`, `intervencoes`, `terreno`, `inclusao`, `orcamento`, `cronograma`, `indicadores` e `riscos`. Ao encerrar, `Registrar Fim Reunião` cruza `cityvision.agent_calls` e o texto final para gravar `status = 'validada'` ou `status = 'condicionada'`.

---

## Agentes, workflows e ferramentas

Todos os **8 workflows principais** estão implementados, sincronizados com o Contrato v2 e integrados ao PostgreSQL (acompanhados do workflow auxiliar [99 - Teste Persistencia SQL.json](workflows/99%20-%20Teste%20Persistencia%20SQL.json) em `/webhook/cityvision/teste-sql` para diagnóstico parametrizado do banco):

| # | Agente (Persona) | Responsável | Modelo NVIDIA NIM | Endpoint Webhook (`POST`) | Code Tool Determinística | Prompt | Workflow n8n |
| :-: | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **01** | **Orquestrador** | Paulo | `nvidia/nemotron-3-ultra-550b-a55b` | `/webhook/cityvision/orquestrador` (+ Chat) | `validar_plano` | [orquestrador.md](prompts/orquestrador.md) | [01 - Orquestrador](workflows/01%20-%20Paulo%20-%20Orquestrador.json) |
| **02** | **Urbanista** (Rafael Alcântara) | Tauan | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/urbanista` | `analisar_uso_do_solo` | [urbanista.md](prompts/urbanista.md) | [02 - Urbanista](workflows/02%20-%20Tauan%20-%20Urbanista.json) |
| **03** | **Economista Urbano** (Francisco) | Matheus | `nvidia/nemotron-3-ultra-550b-a55b` | `/webhook/cityvision/economista` | `simular_orcamento` | [economista-urbano.md](prompts/economista-urbano.md) | [03 - Economista](workflows/03%20-%20Matheus%20-%20Economista%20urbano.json) |
| **04** | **Engenheira de Infraestrutura** (Eng. Marcos Silva) | Bruna | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/infraestrutura` | `analisar_quantitativos` | [engenheiro-infra.md](prompts/engenheiro-infra.md) | [04 - Infraestrutura](workflows/04%20-%20Bruna%20-%20Engenheira%20de%20infraestrutura.json) |
| **05** | **Especialista em Mobilidade** | Expedito | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/mobilidade` | `analisar_acessibilidade` | [especialista-mobilidade.md](prompts/especialista-mobilidade.md) | [05 - Mobilidade](workflows/05%20-%20Expedito%20-%20Especialista%20em%20mobilidade.json) |
| **06** | **Ambientalista** (João Pão) | Mari | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/ambientalista` | `calcular_impacto_ambiental` | [ambientalista.md](prompts/ambientalista.md) | [06 - Ambientalista](workflows/06%20-%20Mari%20-%20Ambientalista.json) |
| **07** | **Apresentador de Projeto** (Cleiton Henrique) | Antonio | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/apresentador` | `validar_relatorio` | [apresentador-projeto.md](prompts/apresentador-projeto.md) | [07 - Apresentador](workflows/07%20-%20Antonio%20-%20Apesentador%20de%20Projeto.json) |
| **08** | **Socióloga Urbana** (Gabriella) | Gabi | `nvidia/nemotron-3.5-bolt-e4b` | `/webhook/cityvision/sociologo` | `analisar_impacto_social` | [sociologo-urbano.md](prompts/sociologo-urbano.md) | [08 - Socióloga](workflows/08%20-%20gabi%20-%20Sociologo%20Urbano%20.json) |

Detalhes sobre os payloads de entrada e limites de cada *Code Tool* estão documentados em [docs/ferramentas.md](docs/ferramentas.md).

---

## Persistência SQL e base de conhecimento

### Modelo de dados e isolamento

Conforme documentado em [docs/persistencia.md](docs/persistencia.md) e [infrastructure/postgres/compose.override.example.yml](infrastructure/postgres/compose.override.example.yml), a persistência roda em um contêiner dedicado **PostgreSQL 16** (`postgres-cityvision`) na rede interna do Docker, **sem portas expostas no host** e totalmente isolado do banco interno do n8n.

A segurança segue o princípio de menor privilégio: migrações DDL são executadas por uma role administrativa (`cityvision_migrator`), enquanto os workflows do n8n conectam-se com a role restrita `cityvision_app` (permissões exclusivas de `SELECT`, `INSERT` e `UPDATE` no schema `cityvision`, sem permissão de `DELETE` ou `DROP`).

```mermaid
erDiagram
    PROJECTS ||--o{ MEETINGS : "origina"
    MEETINGS ||--o{ AGENT_CALLS : "registra"

    PROJECTS {
        uuid id PK
        varchar slug UK
        varchar titulo
        text briefing_original
        numeric orcamento_brl
        numeric area_total_m2
        numeric area_terreno_m2
        integer prazo_meses
    }

    MEETINGS {
        uuid id PK
        uuid project_id FK
        varchar session_id UK
        varchar status "iniciada | em_andamento | validada | condicionada | concluida | falhou | cancelada"
        varchar fase_atual "apresentacao | analise | deliberacao | revisao | consolidacao | entrega"
        integer rodada_atual "CHECK BETWEEN 1 AND 5"
        integer schema_version "DEFAULT 2"
        timestamptz started_at
        timestamptz finished_at
    }

    AGENT_CALLS {
        uuid id PK
        uuid meeting_id FK
        varchar agente
        varchar fase
        integer rodada "CHECK BETWEEN 1 AND 5"
        varchar task_key "UNIQUE (meeting_id, task_key, attempt)"
        integer attempt
        varchar n8n_execution_id
        varchar estado "pendente | executando | concluida | falhou | timeout_incerto | cancelada"
        varchar modelo
        integer duracao_ms
        jsonb request_payload
        jsonb response_payload
    }

    KNOWLEDGE_REFS {
        uuid id PK
        varchar codigo UK
        varchar agente
        varchar categoria "norma_tecnica | legislacao | referencia_academica | parametro_projeto | metodologia"
        varchar titulo
        varchar fonte_oficial
        integer ano
        jsonb parametros_json
        tsvector search_tsv "GIN Index (portuguese)"
    }
```

- **`cityvision.meetings`** ([001_initial.sql](database/migrations/001_initial.sql) + [002_max_rounds_5.sql](database/migrations/002_max_rounds_5.sql)): controla o ciclo de vida da reunião por `session_id`, rastreando a transição de fases, o contador determinístico `rodada_atual` (`1..5`) e o veredito final (`validada` ou `condicionada`).
- **`cityvision.agent_calls`** ([001_initial.sql](database/migrations/001_initial.sql)): armazena cada invocação de especialista com chave de idempotência `UNIQUE (meeting_id, task_key, attempt)`, tempo de resposta em milissegundos (`duracao_ms`), modelo utilizado e os envelopes completos `request_payload` e `response_payload` (`JSONB`).
- **`cityvision.knowledge_refs`** ([003_knowledge_base.sql](database/migrations/003_knowledge_base.sql)): repositório normativo e paramétrico consultado em tempo real pelos 7 especialistas por meio da ferramenta SQL `consultar_base_tecnica` (`postgresTool`), utilizando busca textual `plainto_tsquery('portuguese', $1)` indexada via `GIN(search_tsv)`.

### Base de conhecimento normativa e técnica (28 referências)

Os arquivos [001_knowledge_seed.sql](database/seeds/001_knowledge_seed.sql) (14 registros iniciais) e [002_knowledge_enrichment.sql](database/seeds/002_knowledge_enrichment.sql) (14 registros de enriquecimento) populam **28 referências reais e auditáveis**, evitando alucinação de leis, normas da ABNT ou custos unitários:

| Domínio (`agente`) | Qtd. | Códigos | Principais Normas, Leis, Metodologias e Parâmetros Cadastrados |
| :--- | :-: | :--- | :--- |
| **Geral (Todos)** | 1 | `GER-001` | **ODS 11 (ONU-Habitat / Agenda 2030)** — metas 11.1 a 11.7 para habitação, mobilidade e áreas verdes seguras. |
| **Urbanista** | 5 | `URB-001` a `URB-005` | **Estatuto da Cidade** (Lei 10.257/2001 — ZEIS e função social), **Lei de Parcelamento do Solo** (Lei 6.766/1979), **DOTS / ITDP Brasil** (raio de 400–800 m), Jan Gehl (*Cidades para Pessoas*) e Jane Jacobs (*Uso misto e olhos na rua*). |
| **Economista Urbano** | 4 | `ECO-001` a `ECO-004` | **Referenciais SINAPI (Caixa/IBGE) e SICRO (DNIT) 2024** (parques R$ 450–950/m², edificação comunitária R$ 2.800–4.500/m², pavimento permeável/drenagem R$ 320–680/m²), estruturação **CAPEX/OPEX/Contingência (10–15%)**, análise custo-efetividade (MPOG/IPEA) e modelos de cogestão local (OPEX anual de 4–8% do CAPEX). |
| **Eng. de Infraestrutura** | 4 | `INF-001` a `INF-004` | **Manual de Drenagem Urbana LID/SUDS** (Ministério das Cidades), **Marco Legal do Saneamento** (Lei 11.445/2007 e Lei 14.026/2020), **ABNT NBR 16416:2015** (pavimentos permeáveis, $k \ge 10^{-3}\text{ m/s}$) e **ABNT NBR 5101:2018 / PROCEL Reluz** (iluminação LED eficiente). |
| **Esp. em Mobilidade** | 4 | `MOB-001` a `MOB-004` | **ABNT NBR 9050:2020** (rota acessível $\ge 1,20\text{ m}$, rampa máx. 8,33%), **Política Nacional de Mobilidade Urbana** (Lei 12.587/2012), **NACTO / WRI Brasil** (*Ruas Completas*, ciclovia bidirecional $\ge 2,50\text{ m}$) e **CTB / PNATRANS** (Lei 9.503/1997 — Zona 30 km/h e lombofaixas). |
| **Ambientalista** | 4 | `AMB-001` a `AMB-004` | **IUCN Global Standard for Nature-based Solutions (SbN)**, **Código Florestal** (Lei 12.651/2012 e CONAMA 369/2006 — APPs urbanas), **Política Nacional sobre Mudança do Clima** (Lei 12.187/2009 e Lei 14.904/2024) e Ian McHarg (*Design with Nature*). |
| **Socióloga Urbana** | 4 | `SOC-001` a `SOC-004` | **Prevenção da Gentrificação Verde** (Lefebvre / Isabelle Anguelovski — ZEIS e regularização fundiária), **Gestão Participativa** (Estatuto da Cidade Cap. IV), **Justiça Espacial** (Edward Soja / Milton Santos) e **Marco Legal da Economia Solidária** (Lei 15.068/2024). |
| **Apresentador** | 2 | `APR-001` a `APR-002` | **Guia de Transparência e Linguagem Cidadã** (8 tópicos obrigatórios) e **Indicadores SMART e Matriz de Rastreabilidade** (IPEA). |

---

## Cenários, roteiro e evidências de funcionamento

### Briefings disponíveis no repositório

A pasta [examples/](examples/) reúne três cenários de simulação acadêmica no Recife com diferentes recortes territoriais, tetos financeiros e conflitos socioespaciais prontos para submissão ao Orquestrador:

| Cenário | Arquivo | Escala e População | Teto Orçamentário | Prazo | Conflito Central para Deliberação |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Vila Esperança** | [vila-esperanca.md](examples/vila-esperanca.md) | 10 ha (~300 famílias) | R$ 8.000.000 | 24 meses | Destinação de terreno público de 2.000 m² disputado entre parque arborizado, estacionamento comercial e centro comunitário profissionalizante, sob risco de alagamentos e deslocamento. |
| **Alto das Cirandas** *(novo)* | [alto-das-cirandas.md](examples/alto-das-cirandas.md) | 12 ha (~420 famílias; 160 na parte alta) | R$ 6.000.000 *(Fase 1: até R$ 2 mi em 6 meses)* | 20 meses | Priorização da 1ª parcela entre drenagem/reforma da escadaria de 95 degraus vs. rota acessível sem degraus pela rua de contorno (1,1 km) até a unidade de saúde, preservando as rodas de ciranda. |
| **Feira das Mangueiras** *(novo)* | [feira-das-mangueiras.md](examples/feira-das-mangueiras.md) | 8 ha (~240 famílias e 64 feirantes) | R$ 4.800.000 | 18 meses | Disputa pelos 120 m em frente ao portão da escola municipal entre descarga de caminhões (6h30–7h30) e chegada acessível de crianças/cadeirantes, mantendo os 64 pontos de venda ativos durante a obra. |

### Estudo de caso validado: Antigo Pátio Ferroviário Santa Luzia

Além dos briefings da pasta `examples/`, o sistema completo foi exercitado e auditado de ponta a ponta (E2E) no cenário de requalificação do **Antigo Pátio Ferroviário Santa Luzia**, registrado e validado no PostgreSQL sob o identificador:

- **`meeting_id`:** `624b5692-6af0-439b-beaa-17592b3cef67`
- **Teto Orçamentário do Briefing:** R$ 12.000.000,00
- **Orçamento Consolidado Aprovado:** **R$ 11.416.553,00** (dentro do teto de R$ 12.000.000,00, preservando margem positiva de **R$ 583.447,00** além da reserva técnica de contingência)
- **Status Final Auditado (`cityvision.meetings`):** `validada` (Contrato JSON v2 íntegro, `validar_plano` com `aprovado: true` e 8/8 tópicos obrigatórios auditados no Apresentador)

#### Roteiro executado nas 3 rodadas

1. **Rodada 1 — Análise Técnica Paralela e Primeira Consolidação (`fase: "analise"`):**
   - O Orquestrador disparou simultaneamente os 5 especialistas técnicos iniciais (`urbanista`, `engenheiro_infra`, `especialista_mobilidade`, `ambientalista` e `sociologo_urbano`), que consultaram `cityvision.knowledge_refs` (Estatuto da Cidade, ABNT NBR 9050, NBR 16416, SbN/IUCN e salvaguardas de ZEIS/Economia Solidária) e retornaram propostas estruturadas no Contrato v2.
   - Em seguida, o `economista_urbano` parametrizou os custos preliminares com base nas faixas SINAPI/SICRO (`ECO-003`) e identificou sobreposições de escopo — especialmente entre os dispositivos de drenagem sustentável (SUDS) propostos tanto pela Engenharia de Infraestrutura quanto pelo Ambientalista — e pressões sobre o teto de R$ 12 milhões.
2. **Rodada 2 — Deliberação Focada e Resolução de Conflitos (`fase: "deliberacao"`):**
   - O Orquestrador confrontou os especialistas envolvidos nas divergências espaciais e de escopo: Infraestrutura e Ambientalista unificaram a solução de drenagem verde/SUDS (biovaletas, jardins de chuva e pavimento permeável conectados à rede de microdrenagem) sob identificadores não sobrepostos; Urbanista, Mobilidade e Socióloga compatibilizaram a reconversão dos galpões/áreas abertas do pátio ferroviário com rotas acessíveis contínuas (NBR 9050), espaços de economia solidária e proteção contra gentrificação verde.
3. **Rodada 3 — Revisão Orçamentária, Bloqueio Determinístico e Entrega (`fases: "consolidacao"` e `"entrega"`):**
   - O `economista_urbano` executou `simular_orcamento` eliminando qualquer dupla contagem e consolidando CAPEX + reserva técnica de contingência em **R$ 11.416.553,00** (abaixo do teto de R$ 12.000.000,00), com estimativa separada de OPEX anual e modelo de cogestão comunitária (`ECO-004`).
   - O Orquestrador executou `validar_plano`, confirmando `status: "dentro_dos_limites_informados"` e `aprovado: true` para orçamento, área e prazo.
   - Por fim, o `apresentador_projeto` gerou o plano integrado em linguagem cidadã, validado em todos os 8 tópicos obrigatórios (`diagnostico`, `intervencoes`, `terreno`, `inclusao`, `orcamento`, `cronograma`, `indicadores` e `riscos`), concluindo a reunião como `validada` em `cityvision.meetings`.

### Benchmark de concorrência e testes automatizados

Conforme medido em [docs/benchmark.md](docs/benchmark.md) na execução real da Rodada 1 para os 5 especialistas técnicos iniciais:

| Modo de Execução na Rodada 1 | Tempo Total de Parede | Redução de Latência | Speedup |
| :--- | :---: | :---: | :---: |
| Sequencial (1 especialista por vez) | 40.630 ms (40,63 s) | — | 1,00x |
| **Concorrente (5 especialistas em paralelo)** | **9.089 ms (9,09 s)** | **-77,6%** | **4,47x** |

Latências individuais observadas no disparo paralelo: `ambientalista` (6.388 ms), `sociologo_urbano` (6.976 ms), `urbanista` (8.158 ms), `especialista_mobilidade` (8.496 ms) e `engenheiro_infra` (9.088 ms).

---

## Pré-requisitos e instalação local

### Pré-requisitos

- **Docker** e **Docker Compose** (para execução do n8n e do contêiner `postgres:16-alpine`).
- **Node.js 18+** (para executar os scripts locais de validação e *smoke tests* em `scripts/`).
- **Credencial de API NVIDIA NIM** com acesso aos modelos `nvidia/nemotron-3-ultra-550b-a55b` e `nvidia/nemotron-3.5-bolt-e4b`.

### Passo a passo de configuração

1. **Clone o repositório:**

   ```bash
   git clone https://github.com/Supiidu/N8N-Accenture-PortoDigital.git
   cd N8N-Accenture-PortoDigital
   ```

2. **Suba o banco PostgreSQL 16 isolado:**
   Utilize o arquivo [infrastructure/postgres/compose.override.example.yml](infrastructure/postgres/compose.override.example.yml) junto ao `docker-compose.yml` da sua instância do n8n, criando um arquivo `.env.cityvision` local (nunca versionado) com `POSTGRES_DB`, `POSTGRES_USER` e `POSTGRES_PASSWORD`:

   ```bash
   docker compose up -d postgres-cityvision
   ```

3. **Crie as roles e aplique as migrações e seeds SQL (em ordem):**
   Crie a role de aplicação restrita (`cityvision_app` com `SELECT, INSERT, UPDATE` no schema `cityvision`) e aplique os arquivos SQL de [database/](database/):

   ```bash
   # Migrações estruturais (schema, tabelas, limite de 5 rodadas e base de conhecimento)
   docker compose exec -T postgres-cityvision psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < database/migrations/001_initial.sql
   docker compose exec -T postgres-cityvision psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < database/migrations/002_max_rounds_5.sql
   docker compose exec -T postgres-cityvision psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < database/migrations/003_knowledge_base.sql

   # Seeds das 28 referências normativas, legais e paramétricas
   docker compose exec -T postgres-cityvision psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < database/seeds/001_knowledge_seed.sql
   docker compose exec -T postgres-cityvision psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" < database/seeds/002_knowledge_enrichment.sql
   ```

4. **Configure as credenciais no n8n:**
   - **OpenAI API (NVIDIA NIM):** Base URL `https://integrate.api.nvidia.com/v1`, sua chave da API NVIDIA NIM e opção *Responses API* desativada.
   - **Postgres (`CityVision Postgres App`):** Host `postgres-cityvision`, porta `5432`, banco configurados no `.env.cityvision` e usuário `cityvision_app`.

5. **Importe e ative os workflows:**
   Importe os arquivos de [workflows/](workflows/) (`01` a `08`, e opcionalmente `99`), vincule as duas credenciais acima se os IDs locais diferirem da exportação e ative os workflows (`02` a `08` antes de testar o `01`).

> [!WARNING]
> Na configuração de teste local ([docs/teste-local.md](docs/teste-local.md)), os webhooks internos em `http://127.0.0.1:5678/webhook/cityvision/*` operam com `Authentication: None` para comunicação local dentro da instância n8n. **Nunca exponha a porta `5678` ou túneis públicos (ngrok/Cloudflare) à internet sem habilitar autenticação e TLS.**

---

## Como executar e testar

### 1. Executar uma reunião completa pelo Orquestrador (API REST ou Chat)

Com os workflows `01` a `08` ativos, envie qualquer briefing de [examples/](examples/) pelo **Chat do n8n** no workflow `01` ou via HTTP `POST`:

```bash
curl -X POST http://127.0.0.1:5678/webhook/cityvision/orquestrador \
  -H 'Content-Type: application/json' \
  -d "{
    \"sessionId\": \"vila-esperanca-demo-01\",
    \"briefing\": $(jq -Rs . < examples/vila-esperanca.md)
  }"
```

O endpoint retorna JSON estruturado com `status`, `meetingId` (UUID gravado em `cityvision.meetings`), `sessionId`, `modo`, `rodada` e `output` (relatório consolidado).

### 2. Consultar diretamente um especialista (Contrato JSON v2)

```bash
curl -X POST http://127.0.0.1:5678/webhook/cityvision/economista \
  -H 'Content-Type: application/json' \
  -d '{
    "sessionId": "teste-economista-01",
    "rodada": 1,
    "fase": "analise",
    "pergunta": "Estime CAPEX, OPEX e reserva de contingência para parque de 1.200 m² e centro comunitário de 500 m² dentro do teto de R$ 8.000.000."
  }'
```

### 3. Scripts disponíveis para validação e testes

| Comando | Arquivo | Descrição |
| :--- | :--- | :--- |
| `node scripts/test-response-v2.js` | [test-response-v2.js](scripts/test-response-v2.js) | Executa os 4 testes unitários determinísticos do parser e validador do Contrato JSON v2 (`buildResponseV2`). |
| `node scripts/smoke-test-all.js` | [smoke-test-all.js](scripts/smoke-test-all.js) | Dispara requisições reais para os **7 especialistas** (`02` a `08`), verificando HTTP 200, `schemaVersion === 2`, `status === "ok"` e `validacao.valido === true` (incluindo os 8 tópicos na entrega do Apresentador). Aceita `TEST_MEETING_ID=<uuid>` opcional. |
| `node -e "const v = require('./scripts/validate-plan'); ..."` | [validate-plan.js](scripts/validate-plan.js) | Biblioteca determinística compartilhada com o Orquestrador e o Apresentador (`validateConsolidatedPlan` e `validateDeliveryReport`). |
| `node scripts/apply-v2-pilots.js` | [apply-v2-pilots.js](scripts/apply-v2-pilots.js) | Utilitário de sincronização de `systemMessage` e código de normalização v2 nos workflows pilotos. |

### 4. Iniciar o Painel Analítico de Resultados (`app/`)

A aplicação em [app/](app/) é um visualizador analítico **somente leitura** das reuniões gravadas no PostgreSQL (`127.0.0.1:5433`, lendo as credenciais de `/home/matheus/n8n/.env.cityvision` ou do caminho apontado em `CITYVISION_ENV_FILE`):

```bash
cd app
npm install
npm run dev
```

- **Frontend (React + Vite):** `http://127.0.0.1:5173` (4 abas: *Resumo Executivo*, *Deliberação por Rodadas*, *Matriz Orçamentária & Propostas* e *Base Normativa*)
- **Backend Read-Only (Express + `pg`):** `http://127.0.0.1:3001` (`GET /api/meetings`, `GET /api/meetings/:id` e `GET /api/knowledge`)

---

## Estrutura do repositório

```text
.
├── README.md
├── app/
│   ├── package.json                     # Workspaces (npm run dev sobe API + cliente Vite)
│   ├── client/                          # SPA React + Vite + Tailwind CSS (Design System Polaris Soft)
│   └── server/                          # API Express + pg em modo estrito transaction_read_only=on
├── database/
│   ├── migrations/
│   │   ├── 001_initial.sql              # Schema cityvision: projects, meetings e agent_calls
│   │   ├── 002_max_rounds_5.sql         # Amplia limite determinístico de rodadas para 1..5
│   │   └── 003_knowledge_base.sql       # Tabela cityvision.knowledge_refs + índice GIN FTS
│   └── seeds/
│       ├── 001_knowledge_seed.sql       # 14 referências normativas/acadêmicas iniciais
│       └── 002_knowledge_enrichment.sql # 14 referências adicionais (SINAPI/SICRO, ABNT, NACTO, SbN, ODS 11)
├── docs/
│   ├── benchmark.md                     # Medição real: sequencial (40,63 s) vs paralelo (9,09 s / 4,47x)
│   ├── ferramentas.md                   # Especificação e exemplos das 8 Code Tools em JavaScript
│   ├── orquestracao-hibrida.md          # Arquitetura determinística + semântica e decisão HTTP vs Sub-workflow
│   ├── persistencia.md                  # Isolamento PostgreSQL 16, roles e rotina de backup
│   └── teste-local.md                   # Guia de credenciais, contratos HTTP, timeouts e aceitação
├── examples/
│   ├── alto-das-cirandas.md             # Cenário: escadaria vs rota acessível à saúde (R$ 6 mi / 20 meses)
│   ├── feira-das-mangueiras.md          # Cenário: logística de feira vs acesso escolar (R$ 4,8 mi / 18 meses)
│   └── vila-esperanca.md                # Cenário: revitalização e terreno de 2.000 m² (R$ 8 mi / 24 meses)
├── infrastructure/
│   └── postgres/
│       └── compose.override.example.yml # Serviço Docker postgres-cityvision (postgres:16-alpine)
├── prompts/
│   ├── ambientalista.md
│   ├── apresentador-projeto.md
│   ├── economista-urbano.md
│   ├── engenheiro-infra.md
│   ├── especialista-mobilidade.md
│   ├── orquestrador.md
│   ├── sociologo-urbano.md
│   └── urbanista.md
├── schemas/
│   └── agent-response-v2.json           # JSON Schema oficial do envelope Contrato v2
├── scripts/
│   ├── apply-v2-pilots.js
│   ├── smoke-test-all.js
│   ├── test-response-v2.js
│   ├── validate-plan.js
│   └── validate-response-v2.js
└── workflows/
    ├── 01 - Paulo - Orquestrador.json
    ├── 02 - Tauan - Urbanista.json
    ├── 03 - Matheus - Economista urbano.json
    ├── 04 - Bruna - Engenheira de infraestrutura.json
    ├── 05 - Expedito - Especialista em mobilidade.json
    ├── 06 - Mari - Ambientalista.json
    ├── 07 - Antonio - Apesentador de Projeto.json
    ├── 08 - gabi - Sociologo Urbano .json
    └── 99 - Teste Persistencia SQL.json
```

---

## Reflexões técnicas do projeto (Entrega Final)

### 1. Como o papel e a personalidade de cada agente influenciaram as decisões finais?

A construção de personas com valores explícitos, repertórios normativos distintos e formas próprias de argumentar evitou o consenso artificial típico de um único LLM genérico:

- **Orquestrador:** atuou como mediador neutro e rigoroso, impedido de inventar pareceres técnicos. Sua postura orientada a evidências forçou o grupo a explicitar premissas, resolver pendências em novas rodadas e submeter o plano ao crivo matemático (`validar_plano`) antes de autorizar a entrega.
- **Urbanista (Rafael Alcântara):** pragmático e atento ao "trajeto cotidiano" (inspirado em Jan Gehl e Jane Jacobs), ancorou o debate na escala humana e no uso misto — dividindo glebas degradadas em setores funcionais conectados (lazer, serviços comunitários e circulação ativa) em vez de equipamentos isolados ou murados.
- **Economista Urbano (Francisco):** trouxe disciplina fiscal baseada em referenciais paramétricos reais (SINAPI/SICRO), separando rigorosamente **CAPEX**, **OPEX anual** e **contingência (10–15%)**. Ao não exigir retorno financeiro direto de bens públicos, mas impor teto estrito e sustentabilidade pós-obra, induziu o faseamento de etapas e modelos de cogestão comunitária.
- **Engenheira de Infraestrutura (Eng. Marcos Silva):** perfil analítico e cético frente a propostas puramente estéticas sem suporte de solo ou redes. Garantiu que qualquer ocupação ou parque respeitasse pré-requisitos de esgotamento sanitário, macro/microdrenagem, iluminação LED (NBR 5101) e capacidade geotécnica preliminar.
- **Especialista em Mobilidade:** centrado no pedestre, ciclista e usuário de ônibus (Lei 12.587/2012 e NBR 9050), deslocou propostas centradas em vagas de automóveis para calçadas contínuas ($\ge 1,20\text{ m}$), rampas normativas ($\le 8,33\%$), Zonas 30, travessias elevadas e janelas logísticas compartilhadas.
- **Ambientalista (João Pão):** com voz engajada de quem trata "árvore e solo permeável como infraestrutura, não enfeite", bloqueou soluções de impermeabilização ("praças secas" e canalizações fechadas) em favor de Soluções Baseadas na Natureza (biovaletas, parques alagáveis e sombreamento nativo mensurável).
- **Socióloga Urbana (Gabriella):** empática e crítica, guiada pela pergunta *"quem ganha e quem perde com isso?"*, impediu que a valorização imobiliária gerasse expulsão indireta (*gentrificação verde*), condicionando obras físicas a instrumentos como ZEIS, regularização fundiária, conselhos gestores locais e cotas de economia solidária.
- **Apresentador de Projeto (Cleiton Henrique):** comunicador público transparente e sem jargão, traduziu matrizes técnicas complexas em narrativa acessível para audiências cidadãs, mantendo fidelidade estrita aos números aprovados e expondo claramente riscos e levantamentos pendentes.

### 2. Quais conflitos surgiram entre os agentes e como o Orquestrador os resolveu?

Durante as execuções multiagente (como em Vila Esperança e no Antigo Pátio Ferroviário Santa Luzia), três eixos principais de conflito emergiram organicamente pelas tags `CONFLITO:` e listas `dados.conflitos`:

1. **Sobreposição técnica e orçamentária em Drenagem Sustentável (SUDS):** tanto a **Engenharia de Infraestrutura** (`INF-001` / `INF-003` — pavimentos permeáveis, trincheiras de infiltração e conexão à rede pluvial) quanto o **Ambientalista** (`AMB-001` / `AMB-003` — jardins de chuva, biovaletas e bacias vegetadas de amortecimento) propuseram intervenções de manejo pluvial sobre o mesmo perímetro, gerando dupla contagem espacial e financeira na Rodada 1.
   - *Resolução pelo Orquestrador:* na Rodada 2, o Orquestrador acionou ambos os agentes junto ao Economista Urbano para fundir os escopos complementares em pacote único de infraestrutura verde-cinza (captação/retenção superficial natural pelo Ambientalista integrada ao dimensionamento de base permeável e extravasor de segurança da Infraestrutura), consolidando um único ID de custo no `simular_orcamento`.
2. **Disputa por área finita entre permeabilidade, edificação social e acesso veicular:** o Ambientalista demandava máxima área permeável arborizada; a Socióloga e o Urbanista defendiam área edificada para capacitação/economia solidária; e demandas locais pediam estacionamento ou área de carga/descarga.
   - *Resolução pelo Orquestrador:* mediação por desenho multifuncional validado em `analisar_uso_do_solo` e `validar_plano` — substituindo estacionamentos extensivos por baias operacionais de curta duração/horário controlado (prioridade da Mobilidade pela NBR 9050 e Lei 12.587/2012) e integrando galpões ou centros comunitários compactos com telhados captadores de água a parques permeáveis de uso múltiplo.
3. **Ambição das intervenções vs. Teto Orçamentário e Risco de Gentrificação Verde:** a soma inicial das propostas setoriais mais reserva de contingência pressionava o teto financeiro e elevava o risco de valorização excludente apontado pela Socióloga Urbana.
   - *Resolução pelo Orquestrador:* aplicação de faseamento custo-efetivo (`ECO-002`) pelo Economista Urbano — priorizando saneamento/drenagem, acessibilidade essencial e salvaguardas fundiárias (ZEIS/cogestão) na Fase 1, ajustando escopos não estruturais na Rodada 3 até aprovação estrita em `validar_plano` (como os **R$ 11.416.553** aprovados dentro do teto de **R$ 12.000.000** em Santa Luzia).

### 3. Quais seriam os riscos de um prompt mal configurado para cada um dos 8 agentes?

| Agente | Riscos Críticos de um Prompt Mal Configurado |
| :--- | :--- |
| **01 — Orquestrador** | Entrar em loop infinito de rodadas; responder em nome de especialistas ausentes (alucinação de consenso); omitir restrições numéricas ao repassar contexto; ou aprovar planos que extrapolam orçamento, área ou prazo sem acionar `validar_plano`. |
| **02 — Urbanista** | Propor usos sobrepostos que excedem 100% da área disponível do terreno; ignorar o entorno e fluxos reais de pedestres; ou inventar parâmetros legais de zoneamento municipal inexistentes no briefing. |
| **03 — Economista Urbano** | Alucinar preços unitários "oficiais" sem fonte; somar duas vezes a mesma obra proposta por colegas distintos; esquecer reserva de contingência e custos recorrentes de manutenção (OPEX); ou cortar salvaguardas sociais vitais unilateralmente apenas para fechar a conta. |
| **04 — Eng. de Infraestrutura** | Atestar viabilidade estrutural, geotécnica ou hidrológica definitiva sem sondagem e topografia de campo; aprovar edificações sobre áreas alagáveis sem pré-requisito de drenagem; ou subdimensionar perdas construtivas. |
| **05 — Esp. em Mobilidade** | Priorizar fluidez de automóveis e estacionamento em detrimento de pedestres e transporte coletivo; recomendar rampas/escadarias incompatíveis com a ABNT NBR 9050; ou assumir itinerários de linhas de ônibus e topografias não fornecidos. |
| **06 — Ambientalista** | Adotar preservacionismo inflexível que inviabiliza equipamentos comunitários e acessos essenciais; prometer percentuais exatos de redução de enchentes ou temperatura sem modelagem hidrológica; ou propor arborização sem prever OPEX de manutenção. |
| **07 — Apresentador de Projeto** | Extrapolar o papel comunicador inventando obras, metas ou valores não aprovados pelo Orquestrador; omitir riscos, condicionantes e pendências técnicas para "embelezar" o texto público; ou entregar relatórios incompletos faltando tópicos essenciais. |
| **08 — Socióloga Urbana** | Produzir discursos puramente genéricos sem métricas de famílias atendidas/em risco (`analisar_impacto_social`); ignorar o efeito colateral de *gentrificação verde* gerado pelas melhorias urbanas; ou fabricar dados censitários ausentes do cenário. |

### 4. Quais melhorias arquiteturais foram implementadas para aprimorar a coordenação multiagente?

Para superar as fragilidades clássicas de sistemas multiagentes guiados apenas por conversação livre em texto, foram implementadas sete evoluções arquiteturais concretas no repositório:

1. **Orquestração Híbrida com Máquina de Estados SQL (`Controlador de Estado Híbrido`):** combinação de deliberação LLM com controle determinístico em PostgreSQL (`cityvision.meetings`), impondo classificação explícita de modo (`apresentacao`, `planejamento`, `revisao`) e teto rígido de **5 rodadas** (`CHECK (rodada_atual BETWEEN 1 AND 5)` + `LEAST(5, ...)`).
2. **Padronização do Contrato JSON v2 (`schemaVersion: 2`) e Parser Pós-LLM:** todos os especialistas passaram a emitir dados estruturados (`<<<DADOS_JSON>>>`) auditados por código JavaScript (`buildResponseV2`) antes do retorno HTTP, impedindo IDs duplicados, valores negativos ou origens de custo sem rastreabilidade.
3. **Paralelismo Real na Rodada 1 via Webhooks HTTP Independentes:** substituição da execução sequencial por chamadas concorrentes de ferramentas HTTP na Rodada 1, reduzindo a latência medida de **40,63 s para 9,09 s (-77,6%, speedup de 4,47x)**.
4. **Oito *Code Tools* Determinísticas e Gate de Aprovação:** cada agente recebeu uma ferramenta algorítmica em JavaScript sem dependência externa (`validar_plano`, `analisar_uso_do_solo`, `simular_orcamento`, `analisar_quantitativos`, `analisar_acessibilidade`, `calcular_impacto_ambiental`, `validar_relatorio` e `analisar_impacto_social`), somadas à auditoria regex dos **8 tópicos obrigatórios** no Apresentador.
5. **Isolamento de Memória por Sessão e Apresentador *Stateless*:** janelas de memória (`contextWindowLength: 6`) isoladas por `sessionId` unificado entre Chat e Webhook, enquanto o Apresentador foi arquitetado sem memória para eliminar contaminação entre projetos.
6. **Auditoria Transacional Completa em PostgreSQL 16 (`cityvision.agent_calls`):** gravação automática e idempotente (`UNIQUE (meeting_id, task_key, attempt)`) de cada chamada de especialista com payloads JSONB, latência em ms, status de validação e segregação de privilégios (`cityvision_migrator` vs. `cityvision_app`).
7. **Fundamentação Normativa via Base de Conhecimento SQL (`cityvision.knowledge_refs`):** implementação da ferramenta `consultar_base_tecnica` com Full-Text Search em português (`GIN(search_tsv)`) sobre **28 referências técnicas, legais e paramétricas** (ABNT NBR 9050/16416/5101, Estatuto da Cidade, SINAPI/SICRO, NACTO, IUCN e ODS 11).

---

## Solução de problemas e operação

- **`404 The requested webhook "POST cityvision/..." is not registered`:** os JSONs em `workflows/` são versionados com `"active": false` por segurança. Ative os workflows `02` a `08` e `01` no painel do n8n antes de enviar requisições aos paths `/webhook/cityvision/*`.
- **Falha de conexão SQL (`ECONNREFUSED` ou permissão negada em `cityvision.*`):** verifique se o contêiner `postgres-cityvision` está saudável na mesma rede Docker do n8n (`docker compose ps postgres-cityvision`) e se os `GRANT SELECT, INSERT, UPDATE` no schema `cityvision` foram concedidos à role `cityvision_app`.
- **Timeout ou conexão abortada durante rodada longa:** as ferramentas HTTP do Orquestrador aguardam até `600000 ms` (10 min) com `retryOnFail: false`. Não reenvie manualmente a mesma requisição enquanto uma execução ainda estiver ativa no n8n para evitar gravações concorrentes na mesma `sessionId`.
- **Backup lógico do schema de auditoria:**

  ```bash
  docker compose exec -T postgres-cityvision sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -n cityvision' > backup-cityvision-$(date +%Y%m%d).sql
  ```

---

## Integrantes

| Nome | GitHub | LinkedIn |
| --- | --- | --- |
| Matheus Henrique Ferreira de Lima | [Supiidu](https://github.com/Supiidu) | [LinkedIn](https://www.linkedin.com/in/matheusshenrique/) |
| Paulo Henrique da Silva Pereira | [paupebris](https://github.com/paupebris) | [LinkedIn](https://www.linkedin.com/in/paulo-henrique-da-silva-pereira-61a79b3bb/) |
| Antonio Gabriel Pinheiro da Silva | [git-antonio-pinheiro](https://github.com/git-antonio-pinheiro) | [LinkedIn](https://www.linkedin.com/in/antoniogabrielpnhr/) |
| Bruna Rafaella Alves de Jesus | [Brukiess](https://github.com/Brukiess) | [LinkedIn](https://www.linkedin.com/in/bruna-alves98/) |
| Tauan Moura Braz | — | [LinkedIn](https://www.linkedin.com/in/tauan-moura-697055187/) |
| Gabriella Giovanna Pereira de Figueredo Presbiter | [gabriellapresbitero](https://github.com/gabriellapresbitero) | [LinkedIn](https://www.linkedin.com/in/gabriella-presb%C3%ADtero-25a00a30a/) |
| Mariana Gabriele de Faria Silva | [misakimarii](https://github.com/misakimarii) | [LinkedIn](https://www.linkedin.com/in/mariana-faria-dev/) |
| Expedito Magalhães de Farias Júnior | [expeditomagalhaes-xp](https://github.com/expeditomagalhaes-xp) | [LinkedIn](https://www.linkedin.com/in/expedito-junior-/) |
