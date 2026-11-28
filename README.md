# CityVision AI

![n8n](https://img.shields.io/badge/n8n-automações-EA4B71?logo=n8n&logoColor=white)

A **CityVision AI** é um sistema multiagente desenvolvido com n8n para apoiar o planejamento e a revitalização urbana sustentável. O projeto simula uma consultoria multidisciplinar na qual um orquestrador coordena sete agentes especializados, reunindo perspectivas urbanísticas, ambientais, sociais, econômicas e de infraestrutura em propostas integradas de intervenção urbana.

Desenvolvido no contexto acadêmico da Accenture e do Porto Digital, o sistema explora a colaboração entre agentes de IA, a discussão de conflitos entre propostas e a consolidação de decisões dentro de restrições de orçamento e prazo. As análises são subsídios para planejamento, não pareceres técnicos validados.

## Sumário

- [Arquitetura e fluxo](#arquitetura-e-fluxo)
- [Agentes e workflows](#agentes-e-workflows)
- [Tecnologias e modelos de linguagem](#tecnologias-e-modelos-de-linguagem)
- [Cenário de aplicação](#cenário-de-aplicação)
- [Pré-requisitos](#pré-requisitos)
- [Instalação](#instalação)
- [Uso](#uso)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Estado do projeto](#estado-do-projeto)
- [Integrantes](#integrantes)

## Arquitetura e fluxo

A arquitetura prevê oito workflows independentes no n8n: um para o Orquestrador e um para cada agente especializado. O Orquestrador recebe o briefing, solicita contribuições e conduz a discussão até a consolidação das decisões, encaminhadas ao Apresentador de Projeto.

```mermaid
flowchart TD
    A["Briefing"] --> O["Orquestrador"]
    O <--> U["Urbanista"]
    O <--> I["Engenheiro de Infraestrutura"]
    O <--> M["Especialista em Mobilidade"]
    O <--> V["Ambientalista"]
    O <--> S["Sociólogo Urbano"]
    O <--> E["Economista Urbano"]
    O <--> P["Apresentador de Projeto"]
    P --> R["Plano integrado"]
```

O diagrama representa a arquitetura lógica pretendida. O briefing publicado prevê até três rodadas de debate, revisão das propostas, consolidação dos custos e registro das decisões e questões em aberto. A integração completa ainda não pode ser reproduzida apenas com os arquivos publicados.

Nos workflows do Ambientalista e do Economista Urbano, a estrutura verificada é:

```mermaid
flowchart LR
    W["Webhook POST"] --> A["AI Agent"] --> R["Respond to Webhook"]
    L["Chat Model"] -.-> A
    C["Calculator — Economista"] -.-> A
    M["Simple Memory — Economista"] -.-> A
```

O workflow do Especialista em Mobilidade acrescenta três formas de entrada: chat de teste, webhook HTTP autenticado e chamada como sub-workflow. As entradas são normalizadas para `sessionId`, `rodada` e `mensagem`. O agente utiliza memória por sessão e encaminha a resposta de acordo com a origem da chamada.

```mermaid
flowchart TD
    T["Chat de teste"] --> N["Normaliza entrada"]
    W["Webhook POST autenticado"] --> N
    S["Chamado pelo Orquestrador"] --> N
    N --> A["Agente Especialista em Mobilidade"]
    L["Modelo IA"] -.-> A
    M["Memória por sessão"] -.-> A
    A --> R["Monta resposta"]
    R --> I{"Veio pelo webhook?"}
    I -->|Sim| H["Resposta HTTP"]
    I -->|Não| F["Fim: chat ou sub-workflow"]
```

Essa exportação permite configurar tanto o modo distribuído (chamada pela rede) quanto o modo centralizado (chamada entre workflows). A integração com o Orquestrador ainda depende da publicação e configuração de seu workflow.

## Agentes e workflows

| Agente | Responsabilidade | Prompt / briefing | Workflow |
| --- | --- | --- | --- |
| Orquestrador | Coordenar o debate e consolidar decisões. | [Briefing](prompts/orquestrador.md) | Pendente |
| Urbanista | Definir o conceito de requalificação e o uso do solo. | [Prompt](prompts/urbanista.md) | Pendente |
| Engenheiro de Infraestrutura | Avaliar saneamento, drenagem, redes e viabilidade física. | [Prompt](prompts/engenheiro-infra.md) | Pendente |
| Especialista em Mobilidade | Propor acessibilidade, transporte e segurança viária. | [Prompt](prompts/especialista-mobilidade.md) | [JSON](workflows/6-especialista-mobilidade.json) |
| Ambientalista | Propor soluções baseadas na natureza e resiliência climática. | [Prompt](prompts/ambientalista.md) | [JSON](workflows/ambientalista.json) |
| Sociólogo Urbano | Avaliar inclusão, habitação e riscos de gentrificação. | [Prompt](prompts/sociologo-urbano.md) | Pendente |
| Economista Urbano | Avaliar custos, financiamento e viabilidade econômica. | [Prompt](prompts/economista-urbano.md) | [JSON](workflows/economista-urbano.json) |
| Apresentador de Projeto | Comunicar as decisões aprovadas em linguagem acessível. | [Prompt](prompts/apresentador-projeto.md) | Pendente |

> [!NOTE]
> O arquivo `prompts/orquestrador.md` atualmente contém o briefing da simulação de Vila Esperança, com instruções para conduzir a reunião. A mensagem de sistema definitiva do Orquestrador deverá ser conferida no seu workflow.

## Tecnologias e modelos de linguagem

- [n8n](https://n8n.io/): automação, agentes de IA e webhooks HTTP.
- [NVIDIA NIM](https://build.nvidia.com/): inferência dos modelos Nemotron utilizados pelo Ambientalista e pelo Economista Urbano, via API compatível com OpenAI.
- [Qwen](https://github.com/QwenLM): família do modelo configurado no Especialista em Mobilidade.
- [LM Studio](https://lmstudio.ai/): execução local do modelo Qwen do Especialista em Mobilidade, por meio de uma API compatível com OpenAI.
- OpenAI Chat Model: nó do n8n utilizado para configurar os modelos nos três workflows publicados.
- Calculator e Simple Memory: conectados ao Economista Urbano, com janela de memória configurada em três interações.
- Simple Memory no Especialista em Mobilidade: janela de oito interações, com chave personalizada baseada no `sessionId`.
- Header Auth: autenticação configurada no webhook do Especialista em Mobilidade.

| Agente | Modelo configurado | Ambiente de inferência |
| --- | --- | --- |
| Ambientalista | `nvidia/nemotron-3.5-bolt-e4b` | NVIDIA NIM |
| Economista Urbano | `nvidia/nemotron-3-ultra-550b-a55b` | NVIDIA NIM |
| Especialista em Mobilidade | `qwen/qwen3-4b-2507` | LM Studio (local) |

Os identificadores foram extraídos dos JSONs publicados. A equipe confirmou o uso do NVIDIA NIM para os modelos Nemotron e do LM Studio para a inferência local do Qwen. O projeto combina, portanto, dois ambientes de inferência. Os endereços dos endpoints, as credenciais e os modelos dos demais agentes precisam ser conferidos nas respectivas instâncias ou exportações.

## Cenário de aplicação

O [briefing de Vila Esperança](prompts/orquestrador.md) propõe a revitalização de um bairro fictício do Recife. Todos os dados são simulados para fins acadêmicos.

| Característica | Valor |
| --- | --- |
| Área | 10 hectares |
| População | Aproximadamente 300 famílias |
| Orçamento máximo | R$ 8 milhões |
| Prazo | 24 meses |
| Terreno público em debate | 2.000 m² |

Os desafios incluem alagamentos, saneamento precário, mobilidade e acessibilidade, carência de espaços verdes, condições de moradia e risco de deslocamento dos moradores. A equipe deve discutir alternativas para o terreno público (parque, estacionamento ou espaço comunitário), estimar custos, definir prioridades e apresentar um plano por fases, com indicadores, riscos e hipóteses.

## Pré-requisitos

- Instância do n8n compatível com os nós dos workflows publicados (versão exata não registrada no repositório).
- Acesso aos modelos de linguagem configurados.
- Acesso à API do NVIDIA NIM e credencial válida para executar o Ambientalista e o Economista Urbano.
- LM Studio com o modelo Qwen carregado e servidor local habilitado para executar o Especialista em Mobilidade.
- Credencial do tipo OpenAI API configurada com o endpoint compatível do provedor utilizado.
- Credencial Header Auth para o webhook do Especialista em Mobilidade; o nome e o valor do cabeçalho devem corresponder à configuração local.
- Git para clonar o repositório e, opcionalmente, curl para realizar testes HTTP.

## Instalação

1. Clone o repositório:

   ```bash
   git clone https://github.com/Supiidu/N8N-Accenture-PortoDigital.git
   cd N8N-Accenture-PortoDigital
   ```

2. Importe os JSONs disponíveis em [workflows/](workflows/) na interface do n8n.
3. Configure as credenciais e o endpoint dos modelos nos nós OpenAI Chat Model. Para o Ambientalista e o Economista Urbano, utilize o endpoint da API NVIDIA NIM e sua respectiva credencial. Para o Especialista em Mobilidade, utilize a URL base da API compatível com OpenAI do LM Studio (incluindo `/v1`), acessível a partir da instância do n8n. Se o n8n estiver em um contêiner ou em outra máquina, use um endereço que alcance o servidor do LM Studio, em vez de presumir que `localhost` funciona.
4. Revise os system prompts e as configurações dos webhooks.
5. Ative os workflows para utilizar os endpoints de produção.

A instalação acima permite preparar os três agentes publicados. A reprodução do sistema completo depende dos outros cinco workflows. Não publique chaves de API, tokens ou credenciais.

## Uso

Os workflows do Ambientalista e do Economista Urbano recebem requisições HTTP POST com o campo `pergunta` no corpo JSON. O Especialista em Mobilidade também aceita `mensagem` e suporta informações de sessão e rodada. Os exemplos abaixo utilizam uma instância local do n8n na porta padrão 5678 e workflows ativos.

### Ambientalista

```bash
curl -X POST http://localhost:5678/webhook/ambientalista \
  -H 'Content-Type: application/json' \
  -d '{"pergunta":"Proponha soluções para reduzir alagamentos em Vila Esperança."}'
```

### Economista Urbano

```bash
curl -X POST http://localhost:5678/webhook/cityvision/economista \
  -H 'Content-Type: application/json' \
  -d '{"pergunta":"Avalie a viabilidade econômica do cenário de Vila Esperança com orçamento de R$ 8 milhões."}'
```

### Especialista em Mobilidade

O workflow está inativo na exportação. Importe-o, configure a credencial Header Auth e ative-o para utilizar o webhook de produção. O nome e o valor do cabeçalho de autenticação devem ser definidos nas variáveis de ambiente `CITYVISION_HEADER_NAME` e `CITYVISION_HEADER_VALUE` conforme a credencial local.

```bash
curl -X POST http://localhost:5678/webhook/mobilidade \
  -H 'Content-Type: application/json' \
  -H "${CITYVISION_HEADER_NAME}: ${CITYVISION_HEADER_VALUE}" \
  -d '{"sessionId":"vila-esperanca-01","rodada":1,"mensagem":"Proponha melhorias de acessibilidade e transporte público em Vila Esperança."}'
```

Também é possível testar pelo chat do n8n ou chamar o workflow a partir de outro workflow, passando `sessionId`, `rodada` e `mensagem`. Utilize um identificador de sessão distinto para cada reunião, evitando misturar contextos na memória (o fallback configurado é `sem-sessao`).

### Saída

O Ambientalista e o Economista retornam os campos `agente` e `resposta`. No Economista, o identificador é `economista_urbano`. O Especialista em Mobilidade retorna `agente` (Especialista em Mobilidade), `responsavel` (Expedito), `resposta` e `output` (ambos com o texto gerado pelo agente).

> [!IMPORTANT]
> Na exportação atual do Ambientalista, o campo `agente` está configurado como `infraestrutura`. Esse identificador deve ser corrigido antes da integração definitiva. A documentação descreve a configuração existente; os comandos de exemplo não foram executados nesta revisão.

## Estrutura do repositório

```text
.
├── README.md
├── prompts/
│   ├── ambientalista.md
│   ├── apresentador-projeto.md
│   ├── economista-urbano.md
│   ├── engenheiro-infra.md
│   ├── especialista-mobilidade.md
│   ├── orquestrador.md
│   ├── sociologo-urbano.md
│   └── urbanista.md
└── workflows/
    ├── 6-especialista-mobilidade.json
    ├── ambientalista.json
    └── economista-urbano.json
```

## Estado do projeto

- [x] Documentação dos oito papéis e briefing da simulação.
- [x] System prompts dos sete agentes especializados.
- [x] Três workflows exportados, com modelos e contratos HTTP identificados.
- [ ] Exportação dos cinco workflows restantes e conferência do system prompt do Orquestrador.
- [ ] Correção do identificador de saída do Ambientalista.
- [ ] Validação da integração e execução local completa.
- [ ] Publicação de inputs e outputs reais, capturas de execução e vídeo de demonstração.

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
