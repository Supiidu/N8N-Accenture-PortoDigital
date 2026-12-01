function buildResponseV2({ agente, responsavel, entrada, rawOutput }) {
  const sessionId = entrada.sessionId;
  const rodada = entrada.rodada;
  const fase = entrada.fase;
  const rawText = String(rawOutput ?? '').trim();

  if (!rawText) {
    return {
      schemaVersion: 2,
      agente,
      responsavel,
      sessionId,
      rodada,
      fase,
      status: 'erro',
      resposta: 'O agente não retornou texto.',
      output: 'O agente não retornou texto.',
      dados: null,
      validacao: {
        valido: false,
        obrigatorio: false,
        erros: ['O agente não retornou texto.'],
      },
    };
  }

  const fasesEstruturadas = new Set(['analise', 'deliberacao', 'revisao', 'consolidacao']);
  const obrigatorio = fasesEstruturadas.has(String(fase || '').toLowerCase());
  const origensValidas = new Set(['fornecido', 'hipotese', 'estimativa', 'verificado', 'a_medir']);
  const prioridadesValidas = new Set(['alta', 'media', 'baixa']);

  const regex = /<<<DADOS_JSON>>>([\s\S]*?)<<<FIM_DADOS_JSON>>>/i;
  const match = rawText.match(regex);
  const textoLimpo = match ? rawText.replace(regex, '').trim() : rawText;
  const respostaFinal = textoLimpo || rawText;

  if (!match) {
    return {
      schemaVersion: 2,
      agente,
      responsavel,
      sessionId,
      rodada,
      fase,
      status: 'ok',
      resposta: respostaFinal,
      output: respostaFinal,
      dados: null,
      validacao: {
        valido: !obrigatorio,
        obrigatorio,
        erros: obrigatorio ? ['Bloco <<<DADOS_JSON>>> ausente em fase de planejamento.'] : [],
      },
    };
  }

  const jsonLimpo = match[1]
    .trim()
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  let parsed = null;
  try {
    parsed = JSON.parse(jsonLimpo);
  } catch (e) {
    return {
      schemaVersion: 2,
      agente,
      responsavel,
      sessionId,
      rodada,
      fase,
      status: 'ok',
      resposta: respostaFinal,
      output: respostaFinal,
      dados: null,
      validacao: {
        valido: false,
        obrigatorio,
        erros: ['JSON inválido no bloco DADOS_JSON: ' + String(e.message || e)],
      },
    };
  }

  const erros = [];
  const checkNullableNum = (val, path) => {
    if (val === null) return;
    if (typeof val !== 'number' || !Number.isFinite(val) || val < 0) {
      erros.push(`${path} deve ser número finito >= 0 ou null.`);
    }
  };
  const checkStrArray = (arr, path) => {
    if (!Array.isArray(arr) || arr.some((x) => typeof x !== 'string')) {
      erros.push(`${path} deve ser uma lista de textos.`);
    }
  };

  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
    erros.push('dados deve ser um objeto JSON.');
  } else {
    if (!Array.isArray(parsed.propostas)) {
      erros.push('dados.propostas deve ser uma lista.');
    } else {
      const seenIds = new Set();
      parsed.propostas.forEach((p, i) => {
        const prefix = `propostas[${i}]`;
        if (!p || typeof p !== 'object' || Array.isArray(p)) {
          erros.push(`${prefix} deve ser um objeto.`);
          return;
        }
        if (typeof p.id !== 'string' || !p.id.trim()) {
          erros.push(`${prefix}.id obrigatório.`);
        } else {
          const normId = p.id.trim().toLowerCase();
          if (seenIds.has(normId)) erros.push(`${prefix}.id duplicado: ${p.id}`);
          seenIds.add(normId);
        }
        if (typeof p.titulo !== 'string' || !p.titulo.trim()) erros.push(`${prefix}.titulo obrigatório.`);
        if (typeof p.escopo !== 'string' || !p.escopo.trim()) erros.push(`${prefix}.escopo obrigatório.`);
        if (!prioridadesValidas.has(p.prioridade)) {
          erros.push(`${prefix}.prioridade inválida (use alta, media ou baixa).`);
        }
        checkStrArray(p.problemas_atendidos, `${prefix}.problemas_atendidos`);
        checkNullableNum(p.area_m2, `${prefix}.area_m2`);
        checkNullableNum(p.capex_brl, `${prefix}.capex_brl`);
        checkNullableNum(p.opex_anual_brl, `${prefix}.opex_anual_brl`);
        if (!origensValidas.has(p.origem_custo)) {
          erros.push(`${prefix}.origem_custo inválida.`);
        } else if (p.origem_custo === 'verificado' && (typeof p.referencia !== 'string' || !p.referencia.trim())) {
          erros.push(`${prefix}.referencia obrigatória quando origem_custo for 'verificado'.`);
        }
        checkStrArray(p.premissas, `${prefix}.premissas`);
        checkStrArray(p.dependencias, `${prefix}.dependencias`);
        checkStrArray(p.riscos, `${prefix}.riscos`);
      });
    }

    if (!Array.isArray(parsed.conflitos)) {
      erros.push('dados.conflitos deve ser uma lista.');
    } else {
      parsed.conflitos.forEach((c, i) => {
        const validStr = typeof c === 'string' && c.trim().length > 0;
        const desc = c && typeof c === 'object' && !Array.isArray(c) ? (c.descricao || c.motivo || c.conflito || c.titulo || '') : '';
        const validObj = typeof desc === 'string' && desc.trim().length > 0;
        if (validObj && !c.descricao) c.descricao = desc.trim();
        if (!validStr && !validObj) erros.push(`conflitos[${i}] deve ser texto ou objeto com descricao.`);
      });
    }

    if (!Array.isArray(parsed.indicadores)) {
      erros.push('dados.indicadores deve ser uma lista.');
    } else {
      parsed.indicadores.forEach((ind, i) => {
        if (!ind || typeof ind !== 'object' || Array.isArray(ind)) {
          erros.push(`indicadores[${i}] deve ser um objeto.`);
          return;
        }
        if (typeof ind.nome !== 'string' || !ind.nome.trim()) erros.push(`indicadores[${i}].nome obrigatório.`);
        if (!origensValidas.has(ind.origem)) erros.push(`indicadores[${i}].origem inválida.`);
      });
    }

    checkStrArray(parsed.pendencias, 'dados.pendencias');
  }

  const valido = erros.length === 0;
  return {
    schemaVersion: 2,
    agente,
    responsavel,
    sessionId,
    rodada,
    fase,
    status: 'ok',
    resposta: respostaFinal,
    output: respostaFinal,
    dados: valido ? parsed : null,
    validacao: {
      valido,
      obrigatorio,
      erros,
    },
  };
}

if (typeof module !== 'undefined') module.exports = { buildResponseV2 };
