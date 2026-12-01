const fs = require('fs');
const path = require('path');

const validatorSrc = fs
  .readFileSync(path.join(__dirname, 'validate-response-v2.js'), 'utf8')
  .replace(/if\s*\(typeof module !== 'undefined'\)[\s\S]*$/m, '')
  .trim();

const pilots = [
  {
    workflowFile: 'workflows/02 - Tauan - Urbanista.json',
    promptFile: 'prompts/urbanista.md',
    agente: 'urbanista',
    responsavel: 'Tauan',
  },
  {
    workflowFile: 'workflows/03 - Matheus - Economista urbano.json',
    promptFile: 'prompts/economista-urbano.md',
    agente: 'economista_urbano',
    responsavel: 'Matheus',
  },
];

for (const p of pilots) {
  const wf = JSON.parse(fs.readFileSync(p.workflowFile, 'utf8'));
  const promptText = fs.readFileSync(p.promptFile, 'utf8');

  // 1. Sincronizar systemMessage do Agente IA
  const agentNode = wf.nodes.find((n) => n.name === 'Agente IA');
  if (!agentNode) throw new Error(`Nó Agente IA não encontrado em ${p.workflowFile}`);
  agentNode.parameters.options.systemMessage = promptText;

  // 2. Substituir 'Normalizar resposta' por nó Code determinístico v2 (preservando id, name e position)
  const normNode = wf.nodes.find((n) => n.name === 'Normalizar resposta');
  if (!normNode) throw new Error(`Nó Normalizar resposta não encontrado em ${p.workflowFile}`);

  const jsCode = `${validatorSrc}\n\nconst entrada = $('Normalizar entrada').first().json;\nconst rawOutput = $input.first().json.output;\nreturn [{ json: buildResponseV2({ agente: ${JSON.stringify(p.agente)}, responsavel: ${JSON.stringify(p.responsavel)}, entrada, rawOutput }) }];`;

  normNode.type = 'n8n-nodes-base.code';
  normNode.typeVersion = 2;
  normNode.parameters = {
    mode: 'runOnceForAllItems',
    language: 'javaScript',
    jsCode,
  };

  // 3. Adicionar schemaVersion: 2 em 'Resposta de entrada inválida' (mantém resposta 400 instantânea sem acionar runner)
  const invNode = wf.nodes.find((n) => n.name === 'Resposta de entrada inválida');
  if (invNode && invNode.parameters?.assignments?.assignments) {
    const list = invNode.parameters.assignments.assignments;
    if (!list.some((a) => a.name === 'schemaVersion')) {
      list.unshift({
        id: `${normNode.id.slice(0, -2)}99`,
        name: 'schemaVersion',
        value: 2,
        type: 'number',
      });
    }
  }

  fs.writeFileSync(p.workflowFile, JSON.stringify(wf, null, 2) + '\n', 'utf8');
  console.log(`Sincronizado com sucesso: ${p.workflowFile}`);
}
