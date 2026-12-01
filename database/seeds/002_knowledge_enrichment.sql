INSERT INTO cityvision.knowledge_refs (codigo, agente, categoria, titulo, fonte_oficial, ano, resumo_tecnico, aplicacao_pratica, parametros_json)
VALUES
  -- GERAL (acessível a todos os especialistas)
  ('GER-001', 'geral', 'metodologia', 'ODS 11 — Cidades e Comunidades Sustentáveis (Metas 11.1 a 11.7)', 'ONU-Habitat / Agenda 2030 das Nações Unidas', 2015,
   'Estabelece metas globais para habitação segura e acessível, transporte público sustentável, urbanização inclusiva, proteção do patrimônio cultural/natural e acesso universal a espaços públicos verdes e seguros.',
   'Alinhar indicadores de impacto urbano, cobertura verde por habitante e acessibilidade universal às metas internacionais.',
   '{"ods": "11", "metas_chave": ["11.1_habitacao", "11.2_mobilidade", "11.3_urbanizacao_inclusiva", "11.7_espacos_verdes_seguros"]}'),

  -- URBANISTA
  ('URB-004', 'urbanista', 'metodologia', 'DOTS — Desenvolvimento Orientado ao Transporte Sustentável (Padrão de Qualidade)', 'ITDP Brasil (Instituto de Políticas de Transporte e Desenvolvimento)', 2017,
   'Define oito princípios para adensamento equilibrado próximo a eixos de transporte: caminhar, pedalar, conectar, transporte público, misturar usos, adensar, compactar e mudar.',
   'Estruturar quadras permeáveis, fachadas ativas no térreo e maior densidade construtiva no raio de 400 a 800 metros de estações ou corredores de ônibus.',
   '{"raio_caminhabilidade_m": [400, 800], "principios_dots": 8, "fachada_ativa_min_pct": 60}'),
  ('URB-005', 'urbanista', 'legislacao', 'Diretrizes de Parcelamento do Solo Urbano e Áreas Públicas', 'Lei Federal nº 6.766/1979 (e alterações posteriores)', 1979,
   'Regula o parcelamento do solo para fins urbanos, exigindo infraestrutura básica (escoamento de águas pluviais, iluminação pública, esgotamento sanitário, água potável e vias de circulação) e áreas destinadas a sistemas de circulação e equipamentos comunitários.',
   'Garantir que qualquer parcelamento ou requalificação de gleba preserve áreas institucionais e espaços livres de uso público.',
   '{"infraestrutura_basica_obrigatoria": ["drenagem", "iluminacao", "esgoto", "agua", "vias"]}'),

  -- ECONOMISTA URBANO
  ('ECO-003', 'economista_urbano', 'parametro_projeto', 'Referenciais Unitários de Custos de Obras Civis e Infraestrutura Urbana', 'SINAPI (Caixa/IBGE) e SICRO (DNIT) — Parâmetros de Referência', 2024,
   'Fornece faixas de referência para estimativa paramétrica inicial: urbanização de praças/parques (R$ 450 a R$ 950/m²), edificações comunitárias térreas (R$ 2.800 a R$ 4.500/m²) e drenagem/pavimentação permeável (R$ 320 a R$ 680/m²).',
   'Substituir chutes genéricos por faixas paramétricas auditáveis na composição do CAPEX, declarando explicitamente quando se tratar de estimativa preliminar.',
   '{"parque_urbanizado_brl_m2": [450, 950], "edificacao_comunitaria_brl_m2": [2800, 4500], "pavimento_permeavel_drenagem_brl_m2": [320, 680]}'),
  ('ECO-004', 'economista_urbano', 'metodologia', 'Modelos de Sustentabilidade Operacional, Concessão de Uso e Economia Local', 'Guia de Modelagem Econômico-Financeira de Equipamentos Urbanos', 2021,
   'Avalia mecanismos para reduzir o peso do OPEX no orçamento municipal: cessão de gestão compartilhada com associações locais, quiosques de economia solidária e eficiência energético-hídrica.',
   'Estruturar receitas acessórias ou cogestão comunitária para custear zeladoria e manutenção recorrente de parques e centros culturais.',
   '{"opex_anual_referencia_pct_capex": [4, 8], "instrumentos": ["cogestao_comunitaria", "permissao_uso_economico", "eficiencia_energetica"]}'),

  -- ENGENHEIRO DE INFRAESTRUTURA
  ('INF-003', 'engenheiro_infra', 'norma_tecnica', 'Pavimentos Permeáveis de Concreto — Requisitos e Procedimentos', 'ABNT NBR 16416:2015', 2015,
   'Especifica requisitos para revestimentos permeáveis (peças pré-moldadas, concreto permeável moldado no local e placas) com coeficiente de permeabilidade mínimo de 10^-3 m/s e camada reservatório granular.',
   'Dimensionar passeios, praças secas, ciclovias e estacionamentos de apoio para infiltrar águas pluviais diretamente no subleito.',
   '{"coeficiente_permeabilidade_min_ms": 0.001, "camadas": ["revestimento_permeavel", "assentamento", "base_reservatorio"]}'),
  ('INF-004', 'engenheiro_infra', 'norma_tecnica', 'Iluminação Pública Viária e de Espaços de Pedestres — Eficiência e Segurança', 'ABNT NBR 5101:2018 e Diretrizes PROCEL Reluz', 2018,
   'Define níveis mínimos de iluminância e uniformidade para vias de pedestres, ciclovias e praças, priorizando luminárias LED de alta eficiência com telegestão e redução de ofuscamento.',
   'Aumentar a segurança noturna em parques e travessias com menor consumo energético e menor custo de manutenção.',
   '{"tecnologia": "LED_alta_eficiencia", "foco": ["uniformidade_luminosa", "seguranca_pedestre", "eficiencia_energetica"]}'),

  -- ESPECIALISTA EM MOBILIDADE
  ('MOB-003', 'especialista_mobilidade', 'parametro_projeto', 'Desenho Global de Ruas — Ruas Completas e Infraestrutura Cicloviária', 'NACTO (Global Street Design Guide) / WRI Brasil', 2016,
   'Estabelece geometria viária centrada nas pessoas: faixas de rolamento estreitas (2,80 m a 3,00 m) para induzir baixa velocidade, ciclovias segregadas (mínimo 2,00 m unidirecional / 2,50 m bidirecional) e ilhas de refúgio em travessias.',
   'Redesenhar o sistema viário lindeiro ao empreendimento para eliminar conflitos entre veículos motorizados, ciclistas e pedestres.',
   '{"largura_faixa_veicular_m": [2.8, 3.0], "ciclovia_bidirecional_min_m": 2.5, "conceito": "ruas_completas"}'),
  ('MOB-004', 'especialista_mobilidade', 'legislacao', 'Código de Trânsito Brasileiro — Segurança Viária e Moderação de Tráfego (Zona 30)', 'Lei Federal nº 9.503/1997 (CTB) e Plano Nacional de Redução de Mortes e Lesões no Trânsito (PNATRANS)', 2021,
   'Subordina a operação viária à preservação da vida e à proteção dos usuários mais vulneráveis, amparando implantação de áreas de velocidade reduzida (30 km/h), travessias elevadas e fiscalização.',
   'Propor Zonas 30 e lombofaixas no entorno imediato de escolas, parques e centros comunitários.',
   '{"velocidade_max_zona30_kmh": 30, "dispositivos": ["travessia_elevada", "estreitamento_esquina", "sinalizacao_tatil"]}'),

  -- AMBIENTALISTA
  ('AMB-003', 'ambientalista', 'metodologia', 'Soluções Baseadas na Natureza (SbN) e Florestas Urbanas para Adaptação Climática', 'IUCN Global Standard for Nature-based Solutions / UNEP', 2020,
   'Orienta intervenções que protegem, restauram e manejam ecossistemas urbanos para enfrentar simultaneamente ondas de calor, enchentes e perda de biodiversidade, priorizando espécies nativas regionais.',
   'Estruturar corredores ecológicos urbanos, biovaletas, telhados verdes e estratificação arbórea nativa com meta de sombreamento.',
   '{"beneficios": ["mitigacao_ilha_calor", "retencao_hidrica", "biodiversidade_nativa"], "estrategia": "floresta_urbana_multistrato"}'),
  ('AMB-004', 'ambientalista', 'legislacao', 'Política Nacional sobre Mudança do Clima e Resiliência Hídrica Urbana', 'Lei Federal nº 12.187/2009 e Lei nº 14.904/2024 (Planos de Adaptação à Mudança do Clima)', 2024,
   'Determina a adoção de medidas de adaptação preventiva contra eventos hidrológicos extremos, erosão, elevação do nível do mar e estresse térmico em áreas urbanas vulneráveis.',
   'Dimensionar cotas de implantação e áreas de amortecimento hídrico considerando cenários de chuvas intensas extremas.',
   '{"eixos": ["adaptacao_climatica", "resiliencia_hidrica", "reducao_risco_desastres"]}'),

  -- SOCIÓLOGO URBANO
  ('SOC-003', 'sociologo_urbano', 'referencia_academica', 'Justiça Espacial, Segregação Socioespacial e Equipamentos Públicos de Proximidade', 'Edward Soja (Seeking Spatial Justice) / Milton Santos (O Espaço do Cidadão)', 2010,
   'Analisa como a distribuição desigual de infraestrutura e equipamentos culturais aprofunda a exclusão urbana, defendendo investimentos redistributivos que fortaleçam redes comunitárias existentes.',
   'Garantir acesso gratuito, programação cultural local e integração do equipamento com escolas, associações e trabalhadores informais do território.',
   '{"principios": ["justica_espacial", "acesso_universal_gratuito", "fortalecimento_redes_locais"]}'),
  ('SOC-004', 'sociologo_urbano', 'metodologia', 'Economia Solidária, Trabalho Local e Inclusão Produtiva em Requalificações Urbanas', 'Marco Legal da Economia Solidária (Lei nº 15.068/2024) e Diretrizes de Contratação Local', 2024,
   'Promove a inclusão de cooperativas, artesãos, catadores e mão de obra residente tanto na fase de implantação quanto na operação permanente dos espaços revitalizados.',
   'Reservar boxes/espaços para empreendimentos econômicos solidários do bairro e incluir cláusulas de capacitação e contratação local.',
   '{"mecanismos": ["cooperativas_locais", "economia_solidaria", "capacitacao_comunitaria"]}'),

  -- APRESENTADOR DE PROJETO
  ('APR-002', 'apresentador_projeto', 'metodologia', 'Indicadores SMART e Matriz de Rastreabilidade para Projetos Urbanos', 'Guia Metodológico de Monitoramento e Avaliação de Políticas Urbanas (IPEA)', 2020,
   'Define que todo indicador de entrega deve ser Específico, Mensurável, Atingível, Relevante e Temporal (SMART), distinguindo claramente linha de base medida de metas projetadas.',
   'Consolidar no relatório final uma tabela clara de indicadores com unidade, prazo de aferição e responsável pelo monitoramento.',
   '{"criterios_smart": ["Especifico", "Mensuravel", "Atingivel", "Relevante", "Temporal"]}')
ON CONFLICT (codigo) DO UPDATE SET
  titulo = EXCLUDED.titulo,
  fonte_oficial = EXCLUDED.fonte_oficial,
  ano = EXCLUDED.ano,
  resumo_tecnico = EXCLUDED.resumo_tecnico,
  aplicacao_pratica = EXCLUDED.aplicacao_pratica,
  parametros_json = EXCLUDED.parametros_json;
