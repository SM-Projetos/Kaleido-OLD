# Plano de implementação — visualizadores orgânicos, cores e janela de configurações

> Instrução para agentes: trabalhar em etapas pequenas, revisar o diff e executar verificações disponíveis após cada etapa. Não marcar tarefas como concluídas sem resultado observável. Não alterar main nem o repositório legado Kaleido-Player. Esta etapa está isolada em feature/color-system-fullhd, criada a partir de feature/multiple-visualizers.

**Especificação aprovada:** docs/superpowers/specs/2026-12-18-audio-visualizer-design.md

## Estado inicial observado

Estado após esta etapa: os seis visualizadores estão integrados; a janela de configurações independente e o sistema compartilhado de quatro modos de cor estão implementados. O tamanho físico Full HD foi fixado na janela principal. O build, o smoke test de inicialização QML e os testes unitários passaram no GitHub Actions; a validação visual e de gerenciamento de janelas no CachyOS/KDE ainda depende de teste local.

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

- [x] Verificar build, CI recente e arquivos QML/C++ existentes.
- [x] Definir estado/configuração compartilhada para visualizador, modo de cor, cor sólida, paleta, velocidade RGB, intensidade e tela cheia.
- [ ] Validar valores permitidos e defaults.
- [ ] Testar ciclo dos três visualizadores atuais e manter comportamento existente.

## Etapa 2 — Janela de configurações independente

- [x] Criar SettingsWindow.qml como Window Qt Quick separada, não modal.
- [x] Main abre/mostra a janela via atalho atual C; fechar settings não fecha main nem para o áudio.
- [ ] Janela pode ser movida e redimensionada; confirmar comportamento com compositor Linux.
- [ ] Reabrir mantém configurações de sessão.
- [x] Conectar seleção de visualizador, intensidade e cor sólida a estado compartilhado; alterações aplicadas imediatamente, sem botão Apply.
- [x] Remover o painel embutido da Main e registrar SettingsWindow.qml no CMake (o arquivo antigo ainda existe no repositório, mas não é usado).
- [x] Smoke test QML de inicialização da aplicação passou; abertura/fechamento manual da janela de configurações ainda requer validação desktop.

## Etapa 3 — Sistema de cores compartilhado

- [x] Definir modos solid, rgbCycle, gradient e multiColor com estado compartilhado.
- [x] Cor sólida com presets azul, vermelho, branco, verde, amarelo, roxo e ciano, além de entrada HEX personalizada.
- [x] RGB percorre cores suavemente, com velocidade ajustável e sem flashes/cortes abruptos por interpolação contínua de matiz.
- [x] Gradiente permite duas ou mais cores e interpolação suave.
- [x] Multicolorido distribui simultaneamente várias cores da paleta pelas partes/camadas dos visualizadores.
- [x] Aplicar a todos os seis visualizadores com ColorUtils.js e propriedades compartilhadas.
- [ ] Testar mudança instantânea e consistência ao trocar de visualizador.

## Etapa 4 — Dados musicais mais expressivos

- [ ] Expor energia suavizada de graves, médios, agudos e amplitude/ataque além das 48 bandas.
- [ ] Evitar atualização pesada na thread UI; limitar frequência de publicação e suavizar envelopes.
- [ ] Testes para silêncio, sinal conhecido, valores finitos, resposta relativa das faixas e resets entre músicas.

## Etapa 5 — Organic Flow

- [x] Criar componente visual inicial com fitas/faixas irregulares e luminosas que se cruzam, ondulam e fluem.
- [ ] Usar shader procedural/GPU se compatível; evitar milhares de objetos individuais.
- [ ] Graves modulam largura/amplitude; médios influenciam deformação/fluxo; agudos e transientes influenciam brilho/detalhes.
- [x] Reutilizar sistema de cor sólida e controle de intensidade.
- [ ] Verificar performance, suavidade, contraste e reatividade musical real.

## Etapa 6 — Liquid Pulse

- [x] Criar visual de campos/massas líquidas luminosas ou plasma que se deformam, expandem e pulsam.
- [x] Reagir aos dados musicais de forma distinta do Organic Flow, usando graves para pulsação, médios para deformação e agudos para brilho.
- [x] Reutilizar a cor sólida compartilhada.
- [ ] Validar contraste e custo GPU em desktop.

## Etapa 7 — Particle Ribbons

- [x] Criar fitas com partículas luminosas e trajetórias orgânicas determinísticas.
- [x] Frequências e energia influenciam velocidade, amplitude, tamanho e brilho.
- [x] Definir limites explícitos de 7 fitas × 24 partículas para limitar custo.
- [x] Reutilizar cor sólida compartilhada; desempenho ainda requer medição no desktop.

## Etapa 8 — Integração, documentação e validação

- [x] Integrar as seis opções selecionáveis: Spectrum Bars, Radial Spectrum, Waveform, Organic Flow, Liquid Pulse e Particle Ribbons; validação visual desktop pendente.
- [ ] Confirmar janela de configurações independente, não modal, movível e com preview instantâneo.
- [x] Implementar os quatro modos de cor; validação visual e de CI ainda pendente.
- [x] Atualizar README e especificação para os modos de cor e a janela Full HD.
- [x] Build, smoke test QML e testes unitários passaram no GitHub Actions (run 50506298612).
- [ ] Teste manual no CachyOS/KDE, Wayland e X11, incluindo duas janelas e monitor externo quando disponível; ainda não executado.
- [ ] Reportar pendências sem alegar que testes manuais foram feitos remotamente.

## Etapa adicional — janela principal Full HD fixa

- [x] Definir alvo físico de 1920 × 1080 pixels (16:9).
- [x] Converter para coordenadas Qt usando o device-pixel ratio da tela.
- [x] Fixar largura e altura mínimas e máximas no mesmo tamanho, impedindo redimensionamento para HD ou outras dimensões.
- [ ] Confirmar no CachyOS/KDE que o compositor respeita a geometria fixa.

## Critérios de aceite

- Seis visualizadores funcionais selecionáveis.
- Todas as cores e paletas funcionam em todos os visualizadores.
- RGB muda suavemente e multicolorido exibe cores simultâneas reais.
- Settings é janela independente e não modal; usuário consegue arrastar/posicionar.
- Ajustes aparecem imediatamente durante a música; fechar settings não fecha nem pausa a main.
- Áudio, drag-and-drop, atalhos, capa e letras continuam funcionando.
- Sem controles tradicionais inseridos na composição principal.
- Testes/build/CI e limites de validação reportados honestamente.
