const crypto = require('crypto');

const specialists = [
  {
    agente: 'urbanista',
    url: 'http://127.0.0.1:5678/webhook/cityvision/urbanista',
    fase: 'analise',
    pergunta: 'Proponha o zoneamento inicial para terreno público de 2.000 m² em Vila Esperança (1.200 m² parque, 500 m² centro comunitário, 300 m² circulação).',
  },
  {
    agente: 'economista_urbano',
    url: 'http://127.0.0.1:5678/webhook/cityvision/economista',
    fase: 'analise',
    pergunta: 'Estime CAPEX e OPEX inicial para parque de 1.200 m² e centro comunitário de 500 m² dentro do orçamento teto de R$ 8.000.000 com reserva de R$ 800.000.',
  },
  {
    agente: 'engenheiro_infra',
    url: 'http://127.0.0.1:5678/webhook/cityvision/infraestrutura',
    fase: 'analise',
    pergunta: 'Avalie requisitos de drenagem e saneamento para o terreno de 2.000 m² em Vila Esperança.',
  },
  {
    agente: 'especialista_mobilidade',
    url: 'http://127.0.0.1:5678/webhook/cityvision/mobilidade',
    fase: 'analise',
    pergunta: 'Avalie acessibilidade universal e integração com transporte coletivo no entorno do terreno de 2.000 m².',
  },
  {
    agente: 'ambientalista',
    url: 'http://127.0.0.1:5678/webhook/cityvision/ambientalista',
    fase: 'analise',
    pergunta: 'Avalie conforto térmico, permeabilidade do solo e arborização para o terreno de 2.000 m².',
  },
  {
    agente: 'sociologo_urbano',
    url: 'http://127.0.0.1:5678/webhook/cityvision/sociologo',
    fase: 'analise',
    pergunta: 'Avalie impactos sociais, prevenção de gentrificação e participação comunitária dos moradores de Vila Esperança.',
  },
  {
    agente: 'apresentador_projeto',
    url: 'http://127.0.0.1:5678/webhook/cityvision/apresentador',
    fase: 'entrega',
    pergunta: 'Gere o relatório técnico final cobrindo explicitamente: Diagnóstico da drenagem precária, Intervenções (parque 1200 m² e centro 500 m²), Uso do Terreno (2000 m²), Inclusão Social dos moradores, Orçamento e Reserva (R$ 5.800.000 + R$ 800.000 dentro do teto de R$ 8.000.000), Cronograma (20 meses), Indicadores (60% permeabilidade) e Riscos e Pendências.',
  },
];

(async () => {
  const sessionId = 'smoke-' + crypto.randomUUID().replace(/-/g, '');
  const meetingId = process.env.TEST_MEETING_ID || '';
  console.log(`Iniciando smoke test | sessionId=${sessionId} | meetingId=${meetingId || '(vazio)'}\n`);

  let falhas = 0;
  for (const sp of specialists) {
    const t0 = Date.now();
    try {
      const res = await fetch(sp.url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          meetingId,
          sessionId,
          rodada: sp.fase === 'entrega' ? 3 : 1,
          fase: sp.fase,
          pergunta: sp.pergunta,
        }),
      });
      const ms = Date.now() - t0;
      const body = await res.json();
      const ok =
        res.status === 200 &&
        body.schemaVersion === 2 &&
        body.status === 'ok' &&
        body.validacao?.valido === true;

      if (!ok) falhas++;
      console.log(
        `${ok ? 'PASS' : 'FAIL'} | ${sp.agente.padEnd(24)} | HTTP ${res.status} | ${String(ms).padStart(5)} ms | v2=${body.schemaVersion} | valido=${body.validacao?.valido}`
      );
      if (!ok) {
        console.log('   Detalhes:', JSON.stringify(body.validacao || body));
      }
    } catch (err) {
      falhas++;
      console.log(`FAIL | ${sp.agente.padEnd(24)} | Erro de rede: ${err.message}`);
    }
  }

  console.log(`\nResumo: ${specialists.length - falhas}/${specialists.length} especialistas aprovados.`);
  process.exit(falhas > 0 ? 1 : 0);
})();
