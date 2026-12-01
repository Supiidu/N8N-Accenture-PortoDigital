const assert = require('assert');
const { buildResponseV2 } = require('./validate-response-v2');

const baseEntrada = { sessionId: 'teste-v2', rodada: 1, fase: 'analise' };

// 1. Caso válido completo
const okOutput = `Proposta resumida do Polo Comunitário.

<<<DADOS_JSON>>>
{
  "propostas": [
    {
      "id": "URB-SP1",
      "titulo": "Polo comunitário",
      "escopo": "Espaço aberto e coberto",
      "prioridade": "alta",
      "problemas_atendidos": ["espacos_publicos", "inclusao"],
      "area_m2": 2000,
      "capex_brl": null,
      "opex_anual_brl": null,
      "origem_custo": "a_medir",
      "premissas": ["Estimativa acadêmica"],
      "dependencias": ["infraestrutura"],
      "riscos": ["Validar topografia"]
    }
  ],
  "conflitos": [],
  "indicadores": [{"nome": "Área permeável", "baseline": "a_medir", "meta": "60%", "unidade": "%", "origem": "hipotese"}],
  "pendencias": ["Levantamento topográfico"]
}
<<<FIM_DADOS_JSON>>>`;

const r1 = buildResponseV2({ agente: 'urbanista', responsavel: 'Tauan', entrada: baseEntrada, rawOutput: okOutput });
assert.strictEqual(r1.schemaVersion, 2);
assert.strictEqual(r1.status, 'ok');
assert.strictEqual(r1.validacao.valido, true);
assert.strictEqual(r1.resposta, 'Proposta resumida do Polo Comunitário.');
assert.strictEqual(r1.dados.propostas[0].id, 'URB-SP1');

// 2. Caso inválido (valor negativo + ID duplicado + verificado sem referência)
const badOutput = `Texto qualquer.
<<<DADOS_JSON>>>
{
  "propostas": [
    {"id":"P1","titulo":"A","escopo":"B","prioridade":"alta","problemas_atendidos":[],"area_m2":-10,"capex_brl":100,"opex_anual_brl":null,"origem_custo":"verificado","premissas":[],"dependencias":[],"riscos":[]},
    {"id":"p1","titulo":"A2","escopo":"B2","prioridade":"urgente","problemas_atendidos":[],"area_m2":10,"capex_brl":100,"opex_anual_brl":null,"origem_custo":"estimativa","premissas":[],"dependencias":[],"riscos":[]}
  ],
  "conflitos": [],
  "indicadores": [],
  "pendencias": []
}
<<<FIM_DADOS_JSON>>>`;

const r2 = buildResponseV2({ agente: 'economista_urbano', responsavel: 'Matheus', entrada: baseEntrada, rawOutput: badOutput });
assert.strictEqual(r2.status, 'ok'); // preserva consumidor v1
assert.strictEqual(r2.validacao.valido, false);
assert.strictEqual(r2.dados, null);
assert.ok(r2.validacao.erros.length >= 4);

// 3. Apresentação sem bloco JSON (permitido)
const r3 = buildResponseV2({
  agente: 'urbanista',
  responsavel: 'Tauan',
  entrada: { sessionId: 'teste-v2', rodada: 1, fase: 'apresentacao' },
  rawOutput: 'Olá, sou Rafael Alcântara, Urbanista.',
});
assert.strictEqual(r3.validacao.valido, true);
assert.strictEqual(r3.validacao.obrigatorio, false);
assert.strictEqual(r3.dados, null);

// 4. Fase análise sem bloco JSON (sinaliza falha de validação)
const r4 = buildResponseV2({ agente: 'urbanista', responsavel: 'Tauan', entrada: baseEntrada, rawOutput: 'Apenas texto sem JSON.' });
assert.strictEqual(r4.validacao.valido, false);
assert.strictEqual(r4.validacao.obrigatorio, true);

console.log('Todos os 4 testes unitários do Contrato v2 passaram!');
