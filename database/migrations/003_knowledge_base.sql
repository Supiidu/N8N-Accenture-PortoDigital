-- CityVision AI — Migração 003 (Etapa 7)
-- Base de conhecimento técnica, normativa e acadêmica por especialidade

CREATE TABLE IF NOT EXISTS cityvision.knowledge_refs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo VARCHAR(80) NOT NULL UNIQUE,
    agente VARCHAR(64) NOT NULL,
    categoria VARCHAR(40) NOT NULL
        CHECK (categoria IN ('norma_tecnica', 'legislacao', 'referencia_academica', 'parametro_projeto', 'metodologia')),
    titulo VARCHAR(255) NOT NULL,
    fonte_oficial VARCHAR(255) NOT NULL,
    ano INTEGER,
    resumo_tecnico TEXT NOT NULL,
    aplicacao_pratica TEXT NOT NULL,
    parametros_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    search_tsv TSVECTOR GENERATED ALWAYS AS (
        to_tsvector('portuguese', coalesce(titulo, '') || ' ' || coalesce(resumo_tecnico, '') || ' ' || coalesce(aplicacao_pratica, ''))
    ) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_knowledge_refs_agente ON cityvision.knowledge_refs(agente);
CREATE INDEX IF NOT EXISTS idx_knowledge_refs_tsv ON cityvision.knowledge_refs USING GIN(search_tsv);

GRANT SELECT ON cityvision.knowledge_refs TO cityvision_app;
