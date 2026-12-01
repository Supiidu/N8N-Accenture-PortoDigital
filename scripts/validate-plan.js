function num(x, k, min = 0, strict = false) {
  if (typeof x !== 'number' || !Number.isFinite(x) || x < min || (strict && x === min)) {
    throw new Error('Valor inválido ou ausente: ' + k);
  }
  return x;
}

function round(x) {
  if (!Number.isFinite(x)) throw new Error('Resultado fora do intervalo numérico.');
  return Math.round((x + Number.EPSILON) * 100) / 100;
}

function total(xs, field) {
  if (!Array.isArray(xs) || xs.length === 0 || xs.length > 500) {
    throw new Error('Informe uma lista de 1 a 500 itens.');
  }
  const seen = new Set();
  let sum = 0;
  for (const x of xs) {
    if (!x || typeof x.id !== 'string' || !x.id.trim()) {
      throw new Error('ID de item obrigatório.');
    }
    const id = x.id.trim().toLowerCase();
    if (seen.has(id)) throw new Error('ID duplicado: ' + id);
    seen.add(id);
    sum += num(x[field], field);
  }
  return sum;
}

function validateConsolidatedPlan(q) {
  if (!q || typeof q !== 'object' || Array.isArray(q)) {
    return { status: 'erro', aprovado: false, mensagem: 'Informe um objeto JSON.' };
  }
  try {
    const b = num(q.orcamento_brl, 'orcamento_brl', 0, true);
    const r = num(q.reserva_brl, 'reserva_brl');
    const a = num(q.area_disponivel_m2, 'area_disponivel_m2', 0, true);
    const p = num(q.prazo_limite_meses, 'prazo_limite_meses', 0, true);
    const t = num(q.prazo_planejado_meses, 'prazo_planejado_meses');
    const c = total(q.custos, 'valor_brl');
    const u = total(q.usos, 'area_m2');

    const saldo = round(b - c - r);
    const area = round(a - u);
    const prazo = round(p - t);
    const dentro = saldo >= 0 && area >= 0 && prazo >= 0;

    const violacoes = [];
    if (saldo < 0) violacoes.push(`Orçamento + reserva excedido em R$ ${Math.abs(saldo)}`);
    if (area < 0) violacoes.push(`Área disponível excedida em ${Math.abs(area)} m²`);
    if (prazo < 0) violacoes.push(`Prazo limite excedido em ${Math.abs(prazo)} meses`);

    return {
      status: dentro ? 'dentro_dos_limites_informados' : 'excede_limites',
      aprovado: dentro,
      custos_brl: round(c),
      reserva_brl: r,
      saldo_brl: saldo,
      area_restante_m2: area,
      folga_meses: prazo,
      violacoes,
      limitacao: 'Não verifica completude dos dados, sobreposição real de áreas ou viabilidade técnica.',
    };
  } catch (e) {
    return { status: 'erro', aprovado: false, mensagem: String(e.message || e) };
  }
}

function validateDeliveryReport(reportText) {
  const text = String(reportText || '').trim();
  if (!text) {
    return { valido: false, topicos_presentes: [], topicos_ausentes: ['todos'], erros: ['Relatório vazio.'] };
  }

  const norm = text
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '');

  const topicPatterns = [
    { key: 'diagnostico', re: /\b(diagnostico|problema[s]?|situacao|contexto|cenario|desafio[s]?|deficit|precari[a-z]*)\b/ },
    { key: 'intervencoes', re: /\b(intervenc[a-z]*|proposta[s]?|acao|acoes|obra[s]?|projeto[s]?)\b/ },
    { key: 'terreno', re: /(\bterreno\b|\barea\b|\bm2\b|m²|\buso do solo\b|\bzoneamento\b)/ },
    { key: 'inclusao', re: /\b(inclusao|social|morador[a-z]*|comunidade|acessibilidade|populacao)\b/ },
    { key: 'orcamento', re: /(\borcamento\b|\bcusto[s]?\b|r\$|\bbrl\b|\breserva\b|\bcontingencia\b|\binvestimento\b)/ },
    { key: 'cronograma', re: /\b(cronograma|prazo|meses|etapa[s]?|fase[s]?)\b/ },
    { key: 'indicadores', re: /\b(indicador[a-z]*|meta[s]?|baseline|metrica[s]?)\b/ },
    { key: 'riscos', re: /\b(risco[s]?|pendencia[s]?|limitac[a-z]*|condicion[a-z]*|ressalva[s]?)\b/ },
  ];

  const topicos_presentes = [];
  const topicos_ausentes = [];
  for (const t of topicPatterns) {
    if (t.re.test(norm)) topicos_presentes.push(t.key);
    else topicos_ausentes.push(t.key);
  }

  const erros = [];
  if (topicos_ausentes.length > 0) {
    erros.push(`Tópicos obrigatórios ausentes no relatório: ${topicos_ausentes.join(', ')}.`);
  }

  return {
    valido: erros.length === 0,
    topicos_presentes,
    topicos_ausentes,
    erros,
  };
}

if (typeof module !== 'undefined') {
  module.exports = { validateConsolidatedPlan, validateDeliveryReport };
}
