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
    O --> P["Apresentador de Projeto"]
    P --> R["Plano integrado"]
```

O diagrama representa a arquitetura lógica pretendida. O briefing publicado prevê até três rodadas de debate, revisão das propostas, consolidação dos custos e registro das decisões e questões em aberto. A integração completa ainda não pode ser reproduzida apenas com os arquivos publicados.

Nos dois workflows exportados, a estrutura verificada é:

```mermaid
flowchart LR
    W["Webhook POST"] --> A["AI Agent"] --> R["Respond to Webhook"]
    L["Chat Model"] -.-> A
    C["Calculator — Economista"] -.-> A
    M["Simple Memory — Economista"] -.-> A
```

## Agentes e workflows

| Agente | Responsabilidade | Prompt / briefing | Workflow |
| --- | --- | --- | --- |
| Orquestrador | Coordenar o debate e consolidar decisões. | [Briefing](prompts/orquestrador.md) | Pendente |
| Urbanista | Definir o conceito de requalificação e o uso do solo. | [Prompt](prompts/urbanista.md) | Pendente |
| Engenheiro de Infraestrutura | Avaliar saneamento, drenagem, redes e viabilidade física. | [Prompt](prompts/engenheiro-infra.md) | Pendente |
| Especialista em Mobilidade | Propor acessibilidade, transporte e segurança viária. | [Prompt](prompts/especialista-mobilidade.md) | Pendente |
| Ambientalista | Propor soluções baseadas na natureza e resiliência climática. | [Prompt](prompts/ambientalista.md) | [JSON](workflows/ambientalista.json) |
| Sociólogo Urbano | Avaliar inclusão, habitação e riscos de gentrificação. | [Prompt](prompts/sociologo-urbano.md) | Pendente |
| Economista Urbano | Avaliar custos, financiamento e viabilidade econômica. | [Prompt](prompts/economista-urbano.md) | [JSON](workflows/economista-urbano.json) |
| Apresentador de Projeto | Comunicar as decisões aprovadas em linguagem acessível. | [Prompt](prompts/apresentador-projeto.md) | Pendente |

> [!NOTE]
> O arquivo `prompts/orquestrador.md` atualmente contém o briefing da simulação de Vila Esperança, com instruções para conduzir a reunião. A mensagem de sistema definitiva do Orquestrador deverá ser conferida no seu workflow.

## Tecnologias e modelos de linguagem

- [n8n](https://n8n.io/): automação, agentes de IA e webhooks HTTP.
- [NVIDIA](https://build.nvidia.com/): família Nemotron de modelos de linguagem.
- OpenAI Chat Model: nó do n8n utilizado para configurar os modelos nos dois workflows publicados.
- Calculator e Simple Memory: ferramentas conectadas ao Economista Urbano; a memória está configurada com janela de três interações.

| Agente | Modelo configurado |
| --- | --- |
| Ambientalista | `nvidia/nemotron-3.5-bolt-e4b` |
| Economista Urbano | `nvidia/nemotron-3-ultra-550b-a55b` |

Os identificadores foram extraídos dos JSONs publicados. O endpoint do provedor, as credenciais e os modelos dos demais agentes precisam ser conferidos nas respectivas instâncias ou exportações.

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
- Credencial do tipo OpenAI API configurada com o endpoint compatível do provedor utilizado.
- Git para clonar o repositório e, opcionalmente, curl para realizar testes HTTP.

## Instalação

1. Clone o repositório:

   ```bash
   git clone https://github.com/Supiidu/N8N-Accenture-PortoDigital.git
   cd N8N-Accenture-PortoDigital
   ```

2. Importe os JSONs disponíveis em [workflows/](workflows/) na interface do n8n.
3. Configure as credenciais e o endpoint dos modelos nos nós OpenAI Chat Model.
4. Revise os system prompts e as configurações dos webhooks.
5. Ative os workflows para utilizar os endpoints de produção.

A instalação acima permite preparar os dois agentes publicados. A reprodução do sistema completo depende dos outros seis workflows. Não publique chaves de API, tokens ou credenciais.

## Uso

Os dois workflows exportados recebem requisições HTTP POST com o campo `pergunta` no corpo JSON. Os exemplos abaixo utilizam uma instância local do n8n na porta padrão 5678 e workflows ativos.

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

### Saída

Os nós Respond to Webhook configurados retornam um objeto JSON com os campos `agente` e `resposta`. A resposta contém o texto produzido pelo agente. No Economista, o identificador é `economista_urbano`.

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
    ├── ambientalista.json
    └── economista-urbano.json
```

## Estado do projeto

- [x] Documentação dos oito papéis e briefing da simulação.
- [x] System prompts dos sete agentes especializados.
- [x] Dois workflows exportados, com modelos e contratos HTTP identificados.
- [ ] Exportação dos seis workflows restantes e conferência do system prompt do Orquestrador.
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
