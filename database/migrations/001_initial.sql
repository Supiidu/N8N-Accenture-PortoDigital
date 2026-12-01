-- CityVision AI — Migração inicial (Etapa 2)
-- Escopo: projects, meetings e agent_calls com idempotência e auditoria

CREATE SCHEMA IF NOT EXISTS cityvision;

CREATE TABLE IF NOT EXISTS cityvision.projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug VARCHAR(100) NOT NULL UNIQUE,
    titulo VARCHAR(255) NOT NULL,
    briefing_original TEXT NOT NULL,
    orcamento_brl NUMERIC(14, 2) CHECK (orcamento_brl IS NULL OR orcamento_brl >= 0),
    area_total_m2 NUMERIC(14, 2) CHECK (area_total_m2 IS NULL OR area_total_m2 >= 0),
    area_terreno_m2 NUMERIC(14, 2) CHECK (area_terreno_m2 IS NULL OR area_terreno_m2 >= 0),
    prazo_meses INTEGER CHECK (prazo_meses IS NULL OR prazo_meses > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS cityvision.meetings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id UUID REFERENCES cityvision.projects(id) ON DELETE RESTRICT,
    session_id VARCHAR(150) NOT NULL UNIQUE,
    status VARCHAR(32) NOT NULL DEFAULT 'iniciada'
        CHECK (status IN ('iniciada', 'em_andamento', 'validada', 'condicionada', 'concluida', 'falhou', 'cancelada')),
    fase_atual VARCHAR(32) NOT NULL DEFAULT 'analise'
        CHECK (fase_atual IN ('apresentacao', 'analise', 'deliberacao', 'revisao', 'consolidacao', 'entrega')),
    rodada_atual INTEGER NOT NULL DEFAULT 1 CHECK (rodada_atual BETWEEN 1 AND 3),
    schema_version INTEGER NOT NULL DEFAULT 2,
    git_commit VARCHAR(40),
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    finished_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_meetings_project_id ON cityvision.meetings(project_id);
CREATE INDEX IF NOT EXISTS idx_meetings_status ON cityvision.meetings(status);

CREATE TABLE IF NOT EXISTS cityvision.agent_calls (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meeting_id UUID NOT NULL REFERENCES cityvision.meetings(id) ON DELETE CASCADE,
    agente VARCHAR(64) NOT NULL,
    fase VARCHAR(32) NOT NULL
        CHECK (fase IN ('apresentacao', 'analise', 'deliberacao', 'revisao', 'consolidacao', 'entrega')),
    rodada INTEGER NOT NULL CHECK (rodada BETWEEN 1 AND 3),
    task_key VARCHAR(150) NOT NULL,
    attempt INTEGER NOT NULL DEFAULT 1 CHECK (attempt >= 1),
    n8n_execution_id VARCHAR(64),
    estado VARCHAR(32) NOT NULL DEFAULT 'pendente'
        CHECK (estado IN ('pendente', 'executando', 'concluida', 'falhou', 'timeout_incerto', 'cancelada')),
    modelo VARCHAR(120),
    tokens_entrada INTEGER CHECK (tokens_entrada IS NULL OR tokens_entrada >= 0),
    tokens_saida INTEGER CHECK (tokens_saida IS NULL OR tokens_saida >= 0),
    duracao_ms INTEGER CHECK (duracao_ms IS NULL OR duracao_ms >= 0),
    erro_mensagem TEXT,
    request_payload JSONB,
    response_payload JSONB,
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    finished_at TIMESTAMPTZ,
    CONSTRAINT uq_agent_calls_meeting_task_attempt UNIQUE (meeting_id, task_key, attempt)
);

CREATE INDEX IF NOT EXISTS idx_agent_calls_meeting_rodada ON cityvision.agent_calls(meeting_id, rodada, agente);
CREATE INDEX IF NOT EXISTS idx_agent_calls_estado ON cityvision.agent_calls(estado);
