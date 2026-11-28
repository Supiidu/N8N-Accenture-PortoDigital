# CityVision AI

![n8n](https://img.shields.io/badge/n8n-automações-EA4B71?logo=n8n&logoColor=white) ![Status](https://img.shields.io/badge/documentação-em%20desenvolvimento-orange)

Sistema multiagente de inteligência artificial para planejamento e revitalização urbana sustentável, desenvolvido no contexto da Accenture e do Porto Digital.

## Visão geral

A CityVision AI simula uma consultoria multidisciplinar na qual agentes especializados analisam áreas urbanas degradadas e propõem intervenções considerando uso do solo, infraestrutura, mobilidade, meio ambiente, inclusão social e viabilidade econômica.

O objetivo é integrar diferentes perspectivas em um plano coerente, respeitando as características da área, as necessidades da população e as restrições orçamentárias.

## Arquitetura e fluxo

O n8n é utilizado para organizar as interações entre o Orquestrador e os agentes especializados. Cada agente possui um system prompt próprio, com identidade, responsabilidades, regras de comportamento e formato de resposta.

### Rodada de apresentações

O system prompt atual do Orquestrador define a seguinte sequência de chamadas:

```mermaid
flowchart TD
    A["Solicitação de apresentação"] --> B["Orquestrador"]
    B --> C["Urbanista"]
    C --> D["Engenheiro de Infraestrutura"]
    D --> E["Especialista em Mobilidade"]
    E --> F["Ambientalista"]
    F --> G["Sociólogo Urbano"]
    G --> H["Economista Urbano"]
    H --> I["Apresentador de Projeto"]
    I --> J["Orquestrador: reúne apresentações e encerra a rodada"]
```

O diagrama representa a ordem lógica de chamadas realizadas pelo Orquestrador, não conexões diretas entre os agentes. Caso algum agente falhe, o Orquestrador deve informar a indisponibilidade sem inventar uma resposta.

### Planejamento urbano

O fluxo funcional pretendido é:

1. Receber o briefing da área urbana, incluindo contexto, objetivos e restrições.
2. Elaborar o diagnóstico e as propostas de intervenção com os especialistas.
3. Identificar dependências, divergências e limitações técnicas, sociais, ambientais e econômicas.
4. Consolidar as decisões e encaminhar as propostas aprovadas ao Apresentador de Projeto.
5. Gerar um resumo integrado para apresentação pública.

> [!NOTE]
> A rodada de apresentações está especificada no prompt publicado do Orquestrador. A sequência de planejamento acima descreve o objetivo funcional do sistema, não um workflow cuja implementação integral já tenha sido verificada. O fluxo executável completo será documentado a partir da exportação do n8n.

## Agentes e system prompts

Os prompts estão disponíveis individualmente na pasta [prompts/](prompts/).

| Agente | Responsabilidade | System prompt |
| --- | --- | --- |
| Orquestrador | Coordenar chamadas e reunir contribuições dos especialistas. | [orquestrador.md](prompts/orquestrador.md) |
| Urbanista | Definir o conceito de requalificação e a organização do uso do solo. | [urbanista.md](prompts/urbanista.md) |
| Engenheiro de Infraestrutura | Avaliar viabilidade física, saneamento, drenagem e redes urbanas. | [engenheiro-infra.md](prompts/engenheiro-infra.md) |
| Especialista em Mobilidade | Propor melhorias no transporte, acessibilidade e segurança viária. | [especialista-mobilidade.md](prompts/especialista-mobilidade.md) |
| Ambientalista | Propor soluções baseadas na natureza e resiliência climática. | [ambientalista.md](prompts/ambientalista.md) |
| Sociólogo Urbano | Avaliar inclusão social, habitação e riscos de gentrificação. | [sociologo-urbano.md](prompts/sociologo-urbano.md) |
| Economista Urbano | Analisar custos, financiamento, benefícios e viabilidade econômica. | [economista-urbano.md](prompts/economista-urbano.md) |
| Apresentador de Projeto | Comunicar as decisões aprovadas em um resumo acessível à população. | [apresentador-projeto.md](prompts/apresentador-projeto.md) |

## Tecnologias e modelos de linguagem

- [n8n](https://n8n.io/): automação e orquestração dos agentes.
- LLMs: geração e análise das respostas especializadas.
- Calculator: ferramenta prevista no prompt do Economista Urbano para cálculos financeiros.
- Memória de interações: prevista no prompt do Economista Urbano para continuidade das análises.

Os nomes, versões, provedores e parâmetros dos modelos efetivamente utilizados em cada agente serão registrados após a conferência dos nós de modelo no workflow exportado.

## Entradas e saídas

### Entrada

O sistema recebe solicitações em linguagem natural. Para uma análise urbana, o briefing deve informar, quando disponíveis, a localização, a área, o problema central, os objetivos e o orçamento.

Exemplo ilustrativo de briefing:

```json
{
  "pergunta": "Avalie a revitalização sustentável de uma praça urbana de 8000 m² em Ipojuca, com orçamento de R$ 5 milhões."
}
```

O formato JSON acima é ilustrativo; o contrato definitivo de entrada deverá ser confirmado no nó de entrada do workflow.

### Saída

As respostas esperadas incluem diagnósticos, propostas, dependências entre especialistas, alertas, estimativas justificadas e recomendações. O Apresentador de Projeto deve produzir um resumo integrado com problema, visão, intervenções, custos, fases e benefícios, utilizando apenas decisões aprovadas.

Ainda não há uma saída real registrada neste repositório. Os exemplos de execução serão publicados junto às respectivas evidências.

## Execução local

### Pré-requisitos

- Uma instância do n8n em funcionamento.
- Acesso aos modelos de linguagem configurados no workflow.
- Credenciais dos serviços e ferramentas utilizados, quando aplicável.

### Importação

1. Clone o repositório:

   ```bash
   git clone https://github.com/Supiidu/N8N-Accenture-PortoDigital.git
   cd N8N-Accenture-PortoDigital
   ```

2. Abra o n8n e importe os arquivos JSON exportados dos workflows (pendentes de publicação).
3. Configure as credenciais e os modelos de linguagem de acordo com os nós importados.
4. Confira as mensagens de sistema com os arquivos disponíveis em `prompts/`.
5. Execute o workflow de teste pelo gatilho configurado e confira a saída.

> [!IMPORTANT]
> A exportação do workflow ainda não está disponível neste repositório. A reprodução integral do sistema depende dessa publicação e da confirmação das configurações de execução. Não publique chaves de API, tokens ou credenciais pessoais.

## Evidências de execução

Esta seção será preenchida com registros reais dos testes, incluindo entradas, respostas dos agentes, resultado integrado e capturas das execuções no n8n. Um vídeo de demonstração poderá ser incluído como alternativa à execução ao vivo.

## Estrutura do repositório

```text
.
├── README.md
└── prompts/
    ├── ambientalista.md
    ├── apresentador-projeto.md
    ├── economista-urbano.md
    ├── engenheiro-infra.md
    ├── especialista-mobilidade.md
    ├── orquestrador.md
    ├── sociologo-urbano.md
    └── urbanista.md
```

## Estado da documentação

- [x] System prompts dos oito agentes
- [x] Descrição do projeto e responsabilidades dos agentes
- [x] Descrição da rodada de apresentações e fluxo funcional pretendido
- [ ] Workflow completo do n8n exportado em JSON
- [ ] Identificação das LLMs utilizadas por agente
- [ ] Contrato definitivo de entrada e exemplos reais de saída
- [ ] Evidências de execução e vídeo de backup
- [ ] Validação das instruções de execução local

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
