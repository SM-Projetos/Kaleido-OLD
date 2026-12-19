# Plano de implementação — visualizadores orgânicos, cores e janela de configurações

> Instrução para agentes: trabalhar em etapas pequenas, revisar o diff e executar verificações disponíveis após cada etapa. Não marcar tarefas como concluídas sem resultado observável. Não alterar main nem o repositório legado Kaleido-Player; trabalhar na branch feature/multiple-visualizers.

**Especificação aprovada:** docs/superpowers/specs/2026-12-18-audio-visualizer-design.md

## Estado inicial observado

A branch já contém barras, radial, waveform, painel de configurações embutido, capa/letras e dados de waveform. A janela de configurações ainda precisa ser separada. Os três visualizadores orgânicos, cores compartilhadas e janela independente são novos requisitos. CI e validação de desktop devem ser consultados antes de declarar qualquer estado.

## Princípios

- Preservar reprodução, drop de áudio, atalhos, capa e sincronização de letras.
- Não adicionar controles de reprodução à janela principal.
- Reatividade deve vir de amostras decodificadas e FFT real; nada de simular o áudio com random.
- Preferir renderização GPU/GLSL para efeitos fluidos; medir performance e confirmar suporte no Qt Quick do projeto.
- A janela de configurações é separada, não modal, movível e pode permanecer aberta enquanto a main é usada.
- Cada alteração de configuração atualiza o preview em tempo real.
- Valores de configuração devem viver em uma única fonte de estado compartilhado, não em propriedades duplicadas de janelas/componentes.
- Implementar testes ou smoke checks por etapa; reportar o que não pôde ser validado.

## Etapa 1 — Revisão e base de estado visual

- [ ] Verificar build, CI recente e arquivos QML/C++ existentes.
- [ ] Definir estado/configuração compartilhada para visualizador, modo de cor, cor sólida, paleta, velocidade RGB, intensidade e tela cheia.
- [ ] Validar valores permitidos e defaults.
- [ ] Testar ciclo dos três visualizadores atuais e manter comportamento existente.

## Etapa 2 — Janela de configurações independente

- [ ] Criar SettingsWindow.qml como Window Qt Quick separada, não modal.
- [ ] Main abre/mostra a janela via atalho atual C; fechar settings não fecha main nem para o áudio.
- [ ] Janela pode ser movida e redimensionada; confirmar comportamento com compositor Linux.
- [ ] Reabrir mantém configurações de sessão.
- [ ] Conectar todos os controles a estado compartilhado; alterações aplicadas imediatamente, sem botão Apply.
- [ ] Remover ou adaptar VisualizerSettings.qml embutido para não manter dois painéis concorrentes.
- [ ] Smoke test QML para criação, abertura/fechamento e sincronização básica de estado.

## Etapa 3 — Sistema de cores compartilhado

- [ ] Definir paletas e modo solid, rgbCycle, gradient, multiColor.
- [ ] Cor sólida com presets azul, vermelho, branco, verde, amarelo, roxo, ciano e custom.
- [ ] RGB percorre cores suavemente, velocidade ajustável e sem flashes.
- [ ] Gradiente permite duas ou mais cores e interpolação suave.
- [ ] Multicolorido mostra várias cores simultaneamente (ex. vermelho/amarelo/verde, arco-íris).
- [ ] Aplicar a todos os seis visualizadores com API comum.
- [ ] Testar mudança instantânea e consistência ao trocar de visualizador.

## Etapa 4 — Dados musicais mais expressivos

- [ ] Expor energia suavizada de graves, médios, agudos e amplitude/ataque além das 48 bandas.
- [ ] Evitar atualização pesada na thread UI; limitar frequência de publicação e suavizar envelopes.
- [ ] Testes para silêncio, sinal conhecido, valores finitos, resposta relativa das faixas e resets entre músicas.

## Etapa 5 — Organic Flow

- [ ] Criar componente visual com fitas/faixas irregulares e luminosas que se cruzam, ondulam e fluem.
- [ ] Usar shader procedural/GPU se compatível; evitar milhares de objetos individuais.
- [ ] Graves modulam largura/amplitude; médios influenciam deformação/fluxo; agudos e transientes influenciam brilho/detalhes.
- [ ] Reutilizar sistema de cores e controles de intensidade.
- [ ] Verificar performance, suavidade, contraste e reatividade musical real.

## Etapa 6 — Liquid Pulse

- [ ] Criar visual de campos/massas líquidas luminosas ou plasma que se deformam, expandem e pulsam.
- [ ] Reagir aos dados musicais de forma distinta do Organic Flow.
- [ ] Reutilizar sistema de cores.
- [ ] Validar contraste e custo GPU.

## Etapa 7 — Particle Ribbons

- [ ] Criar fios/partículas com rastros e trajetórias orgânicas.
- [ ] Frequências e energia influenciam velocidade, densidade, tamanho e brilho.
- [ ] Definir limites de partículas e qualidade escalável para evitar custo excessivo.
- [ ] Reutilizar sistema de cores e validar desempenho.

## Etapa 8 — Integração, documentação e validação

- [ ] Confirmar seis opções selecionáveis: Spectrum Bars, Radial Spectrum, Waveform, Organic Flow, Liquid Pulse, Particle Ribbons.
- [ ] Confirmar janela de configurações independente, não modal, movível e com preview instantâneo.
- [ ] Confirmar os quatro modos de cor: sólida, RGB animado, gradiente, multicolorido.
- [ ] Atualizar README, atalhos e especificação se comportamento real divergir.
- [ ] Build + testes + CI; anotar link/resultado.
- [ ] Teste manual no CachyOS/KDE, Wayland e X11, incluindo duas janelas e monitor externo quando disponível.
- [ ] Reportar pendências sem alegar que testes manuais foram feitos remotamente.

## Critérios de aceite

- Seis visualizadores funcionais selecionáveis.
- Todas as cores e paletas funcionam em todos os visualizadores.
- RGB muda suavemente e multicolorido exibe cores simultâneas reais.
- Settings é janela independente e não modal; usuário consegue arrastar/posicionar.
- Ajustes aparecem imediatamente durante a música; fechar settings não fecha nem pausa a main.
- Áudio, drag-and-drop, atalhos, capa e letras continuam funcionando.
- Sem controles tradicionais inseridos na composição principal.
- Testes/build/CI e limites de validação reportados honestamente.
