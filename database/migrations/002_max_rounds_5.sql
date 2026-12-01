-- CityVision AI — Migração 002 (Etapa 4)
-- Amplia o limite determinístico de rodadas por reunião de 3 para 5

ALTER TABLE cityvision.meetings
  DROP CONSTRAINT IF EXISTS meetings_rodada_atual_check,
  ADD CONSTRAINT meetings_rodada_atual_check CHECK (rodada_atual BETWEEN 1 AND 5);

ALTER TABLE cityvision.agent_calls
  DROP CONSTRAINT IF EXISTS agent_calls_rodada_check,
  ADD CONSTRAINT agent_calls_rodada_check CHECK (rodada BETWEEN 1 AND 5);
