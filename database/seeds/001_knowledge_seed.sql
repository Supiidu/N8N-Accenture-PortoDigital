INSERT INTO cityvision.knowledge_refs (codigo, agente, categoria, titulo, fonte_oficial, ano, resumo_tecnico, aplicacao_pratica, parametros_json)
VALUES
  -- URBANISTA
  ('URB-001', 'urbanista', 'legislacao', 'Estatuto da Cidade — Função Social e Instrumentos Urbanísticos', 'Lei Federal nº 10.257/2001', 2001,
   'Estabelece diretrizes gerais da política urbana, ordenando o pleno desenvolvimento das funções sociais da cidade e da propriedade urbana, com gestão democrática e justa distribuição dos benefícios da urbanização.',
   'Fundamentar parcelamento, uso e ocupação do solo, ZEIS, outorga onerosa e priorização de equipamentos públicos em áreas degradadas.',
   '{"instrumentos": ["ZEIS", "Parcelamento Edificação Compulsórios", "Gestão Democrática"]}'),
  ('URB-002', 'urbanista', 'referencia_academica', 'Cidades para Pessoas — Escala Humana e Vitalidade Urbana', 'Jan Gehl (Island Press / Perspectiva)', 2010,
   'Demonstra que espaços públicos bem-sucedidos dependem de fachadas ativas, permeabilidade visual, permanência segura, microclima confortável e prioridade ao pedestre.',
   'Orientar o desenho de praças, parques lineares e centros comunitários evitando áreas residuais isoladas ou muradas.',
   '{"principios": ["fachadas_ativas", "escala_humana", "permanencia", "permeabilidade_visual"]}'),
  ('URB-003', 'urbanista', 'referencia_academica', 'Morte e Vida de Grandes Cidades — Diversidade de Usos e Vigilância Natural', 'Jane Jacobs', 1961,
   'Analisa a importância da mistura de usos primários, quadras curtas e olhos na rua para segurança pública e coesão comunitária.',
   'Integrar usos culturais, comunitários e de lazer no mesmo perímetro para garantir ocupação em diferentes turnos do dia.',
   '{"principios": ["uso_misto", "olhos_na_rua", "vitalidade_diurna_noturna"]}'),

  -- ECONOMISTA URBANO
  ('ECO-001', 'economista_urbano', 'metodologia', 'Estruturação de CAPEX, OPEX e Contingência em Projetos Urbanos', 'Guia de Engenharia de Custos e Viabilidade de Projetos Públicos', 2020,
   'Separa investimento inicial de implantação (CAPEX), custo recorrente anual de operação e manutenção (OPEX) e reserva técnica de contingência para imprevistos de obra.',
   'Garantir que toda intervenção urbana preveja sustentabilidade financeira pós-obra (manutenção de áreas verdes, zeladoria e energia) além do custo de construção.',
   '{"reserva_contingencia_recomendada_pct": [10, 15], "componentes": ["CAPEX", "OPEX_anual", "contingencia"]}'),
  ('ECO-002', 'economista_urbano', 'metodologia', 'Análise Custo-Efetividade e Priorização por Fases em Orçamento Restrito', 'Manual de Avaliação Socioeconômica de Projetos (MPOG / IPEA)', 2018,
   'Orienta o escalonamento de investimentos em etapas funcionais quando o teto orçamentário exige priorizar intervenções de maior retorno social imediato.',
   'Dividir o plano em Fase 1 (infraestrutura essencial e segurança) e Fase 2 (equipamentos complementares) sem comprometer a reserva de contingência.',
   '{"criterios": ["custo_beneficio_social", "faseamento", "teto_orcamentario"]}'),

  -- ENGENHEIRO DE INFRAESTRUTURA
  ('INF-001', 'engenheiro_infra', 'parametro_projeto', 'Drenagem Urbana Sustentável e Controle na Fonte (LID / SUDS)', 'Manual de Drenagem e Manejo de Águas Pluviais Urbanas — Ministério das Cidades', 2005,
   'Prioriza retenção, infiltração e detenção das águas pluviais na origem por meio de jardins de chuva, valas de infiltração, pavimentos permeáveis e bacias de amortecimento.',
   'Reduzir pico de vazão e alagamentos em terrenos urbanos degradados antes do lançamento na rede pública convencional.',
   '{"solucoes": ["jardins_de_chuva", "pavimento_permeavel", "bacia_detencao", "trincheira_infiltracao"]}'),
  ('INF-002', 'engenheiro_infra', 'legislacao', 'Marco Legal do Saneamento Básico — Universalização e Drenagem', 'Lei Federal nº 11.445/2007 (atualizada pela Lei nº 14.026/2020)', 2020,
   'Define diretrizes nacionais para abastecimento de água, esgotamento sanitário, limpeza urbana e manejo de águas pluviais.',
   'Exigir compatibilização entre redes de esgoto e drenagem pluvial para evitar ligações clandestinas e contaminação hídrica.',
   '{"eixos": ["agua", "esgoto", "residuos_solidos", "drenagem_pluvial"]}'),

  -- ESPECIALISTA EM MOBILIDADE
  ('MOB-001', 'especialista_mobilidade', 'norma_tecnica', 'Acessibilidade a Edificações, Mobiliário, Espaços e Equipamentos Urbanos', 'ABNT NBR 9050:2020', 2020,
   'Estabelece critérios e parâmetros técnicos de desenho universal: rotas acessíveis livres de obstáculos, piso tátil, rampas com inclinação máxima normativa e travessias rebaixadas.',
   'Aplicar em todos os percursos de pedestres, acessos a equipamentos públicos e conexões com pontos de ônibus.',
   '{"largura_minima_faixa_livre_m": 1.20, "inclinacao_max_rampa_pct": 8.33, "desenho_universal": true}'),
  ('MOB-002', 'especialista_mobilidade', 'legislacao', 'Política Nacional de Mobilidade Urbana — Prioridade aos Modos Ativos e Coletivos', 'Lei Federal nº 12.587/2012', 2012,
   'Determina a prioridade dos modos de transporte não motorizados sobre os motorizados e dos serviços de transporte público coletivo sobre o transporte individual motorizado.',
   'Justificar alargamento de calçadas, moderação de tráfego (traffic calming), ciclovias e integração com transporte coletivo.',
   '{"hierarquia": ["pedestres", "ciclistas", "transporte_coletivo", "carga", "individual_motorizado"]}'),

  -- AMBIENTALISTA
  ('AMB-001', 'ambientalista', 'referencia_academica', 'Design with Nature — Planejamento Ecológico e Infraestrutura Verde', 'Ian L. McHarg', 1969,
   'Fundamenta o planejamento territorial na leitura integrada de hidrologia, solo, vegetação e microclima, tratando sistemas naturais como infraestrutura essencial.',
   'Preservar linhas de drenagem natural, ampliar cobertura arbórea nativa e maximizar permeabilidade do solo para mitigar ilhas de calor.',
   '{"principios": ["infraestrutura_verde", "hidrologia_natural", "conforto_microclimatico"]}'),
  ('AMB-002', 'ambientalista', 'legislacao', 'Código Florestal Brasileiro e Áreas de Preservação Permanente Urbanas', 'Lei Federal nº 12.651/2012 e Resolução CONAMA nº 369/2006', 2012,
   'Regula a proteção da vegetação nativa, faixas marginais de cursos d água e critérios excepcionais para intervenção de utilidade pública ou interesse social em APP.',
   'Verificar existência de corpos hídricos, nascentes ou declividades acentuadas no terreno antes de definir áreas edificáveis.',
   '{"exigencias": ["faixa_marginal_hidrica", "vegetacao_nativa", "interesse_social_baixo_impacto"]}'),

  -- SOCIÓLOGO URBANO
  ('SOC-001', 'sociologo_urbano', 'referencia_academica', 'O Direito à Cidade e Prevenção da Gentrificação Verde', 'Henri Lefebvre / Isabelle Anguelovski (Barcelona Lab for Urban Environmental Justice)', 2018,
   'Alerta que requalificações ambientais sem proteção fundiária podem elevar o valor imobiliário e expulsar moradores de baixa renda (gentrificação verde).',
   'Vincular projetos de parques e praças a instrumentos de permanência habitacional (ZEIS, regularização fundiária) e cogestão comunitária.',
   '{"salvaguardas": ["ZEIS", "regularizacao_fundiaria", "conselho_gestor_local", "economia_solidaria"]}'),
  ('SOC-002', 'sociologo_urbano', 'metodologia', 'Participação Comunitária e Diagnóstico Participativo em Territórios Vulneráveis', 'Estatuto da Cidade (Cap. IV) / Metodologia de Planejamento Participativo', 2001,
   'Estabelece audiências, oficinas territoriais e comitês locais de acompanhamento como condição de legitimidade e apropriação social de obras urbanas.',
   'Prever etapas de escuta ativa no cronograma antes do projeto executivo e definir indicadores de uso comunitário pós-ocupação.',
   '{"mecanismos": ["oficinas_territoriais", "comite_acompanhamento", "indicadores_apropriacao"]}'),

  -- APRESENTADOR DE PROJETO
  ('APR-001', 'apresentador_projeto', 'metodologia', 'Comunicação Pública e Prestação de Contas em Projetos Urbanos', 'Guia de Transparência e Linguagem Cidadã na Gestão Pública', 2021,
   'Orienta traduzir parâmetros técnicos e orçamentários em linguagem clara, rastreável e transparente para audiências públicas e tomadores de decisão.',
   'Estruturar entregas cobrindo diagnóstico, intervenções, terreno, inclusão, orçamento/reserva, cronograma, indicadores e riscos sem extrapolar dados aprovados.',
   '{"topicos_obrigatorios": 8, "principios": ["clareza", "rastreabilidade", "linguagem_cidada"]}')
ON CONFLICT (codigo) DO UPDATE SET
  titulo = EXCLUDED.titulo,
  fonte_oficial = EXCLUDED.fonte_oficial,
  ano = EXCLUDED.ano,
  resumo_tecnico = EXCLUDED.resumo_tecnico,
  aplicacao_pratica = EXCLUDED.aplicacao_pratica,
  parametros_json = EXCLUDED.parametros_json;
