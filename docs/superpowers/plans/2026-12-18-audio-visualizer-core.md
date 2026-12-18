# Núcleo de áudio e espectro — Plano de implementação

> **Para agentes de implementação:** executar tarefa por tarefa, seguindo TDD. Cada etapa deve ser verificada antes de avançar.

**Objetivo:** implementar reprodução de arquivos locais e um espectro musical real, sem controles visíveis, para gravação de vídeos.

**Arquitetura:** Qt Multimedia reproduz e fornece buffers decodificados; C++ calcula FFT e bandas; QML desenha apenas a visualização. A janela recebe arquivos por arrastar e soltar e oferece atalhos invisíveis.

**Tecnologias:** C++17, Qt 6.8+, Qt Quick, Qt Multimedia, Qt Test e CMake.

**Estado em 2026-12-18:** implementação inicial concluída. CI remoto no Ubuntu 24.04 confirmou configuração, compilação, inicialização QML em modo offscreen e testes unitários. A inspeção visual, reprodução real, codecs, troca de faixas e atalhos funcionais ainda dependem de teste no desktop. As etapas TDD de demonstrar falha antes da implementação não foram executadas e permanecem desmarcadas.

**Especificação:** `docs/superpowers/specs/2026-12-18-audio-visualizer-design.md`

## Restrições globais

- Requisito mínimo: Qt 6.8.
- C++17; não adicionar dependências de FFT externas nesta etapa.
- `QAudioBufferOutput` requer backend FFmpeg.
- Nenhum controle, barra, texto, indicador ou metadado de reprodução pode aparecer na composição visual.
- Espaço alterna reprodução/pausa; seta direita avança 5 segundos; seta esquerda retrocede 5 segundos.
- A reprodução começa automaticamente ao receber um arquivo local válido.
- Um novo arquivo substitui a faixa atual.
- O espectro deve ser calculado a partir das amostras reais de áudio.
- Não afirmar testes locais no CachyOS ou Wayland sem executá-los.

## Pontos de revisão e entradas críticas

- Buffer vazio ou formato de amostra não suportado: ignorar com segurança e limpar o espectro quando necessário.
- Arquivo inexistente, URL remota ou mídia sem áudio: não travar nem deixar a faixa anterior em estado inconsistente.
- Troca de faixa durante reprodução: desconectar/limpar estado antigo e iniciar somente a nova fonte.
- Seek antes de a duração ser conhecida: não produzir posição negativa; aplicar o seek quando houver duração válida.
- Silêncio e picos próximos do limite: manter bandas estáveis, finitas e normalizadas.

---

### Tarefa 1: Analisador FFT independente

**Arquivos:**
- Criar: `src/audio/AudioSpectrumAnalyzer.h`
- Criar: `src/audio/AudioSpectrumAnalyzer.cpp`
- Criar: `tests/AudioSpectrumAnalyzerTest.cpp`
- Modificar: `CMakeLists.txt`

**Interface:**
- `AudioSpectrumAnalyzer::bandCount()` retorna `int` constante igual a 48.
- `AudioSpectrumAnalyzer::analyze(const QVector<float>& samples, int sampleRate)` retorna `QVector<float>` com 48 valores finitos entre 0.0 e 1.0.
- A entrada representa áudio mono normalizado em ponto flutuante. Usar janela Hann, FFT radix-2 com tamanho 2048 e 48 bandas logarítmicas entre 40 Hz e 16 kHz (limitadas a Nyquist). Amostras insuficientes ou taxa inválida retornam 48 zeros.

- [ ] **Passo 1: escrever testes que falham**
  - `silenceProducesFortyEightZeroBands`: 2048 amostras zero geram 48 zeros.
  - `knownSineProducesEnergyInExpectedBand`: senoide de 1 kHz gera energia maior que zero na banda que contém 1 kHz.
  - `invalidInputReturnsFiniteZeroBands`: vetor vazio e taxa de amostragem inválida geram 48 zeros.
  - `allBandValuesAreFiniteAndNormalized`: sinal de amplitude elevada não gera NaN/Inf nem valores fora de [0,1].

- [ ] **Passo 2: executar os testes e confirmar falha pela ausência do analisador.**
- [x] **Passo 3: implementar FFT radix-2, janela Hann, agregação logarítmica e normalização.**
- [x] **Passo 4: executar novamente os testes; todos devem passar.**
- [x] **Passo 5: compilar o alvo de testes e registrar o resultado.**

### Tarefa 2: Motor de reprodução e captura de buffers

**Arquivos:**
- Criar: `src/audio/AudioEngine.h`
- Criar: `src/audio/AudioEngine.cpp`
- Modificar: `CMakeLists.txt`
- Modificar: `src/main.cpp`

**Interface:**
- Classe `AudioEngine : public QObject`, com propriedades de leitura `playing`, `duration`, `position` e `spectrum`.
- Slots: `load(const QUrl&)`, `togglePlayback()`, `seekBy(qint64 milliseconds)`.
- Sinais de notificação das propriedades e `errorOccurred(const QString&)`.
- `seekBy` soma o deslocamento à posição atual e limita o resultado entre zero e duração, quando conhecida.
- Criar `QMediaPlayer`, `QAudioOutput` e `QAudioBufferOutput`; conectar buffers ao analisador; publicar o espectro em frequência limitada à atualização da interface.
- Registrar o objeto como contexto QML antes de carregar a janela.

- [x] **Passo 1: adicionar testes para cálculo/clamp de seek em helper puro, cobrindo avanço, retrocesso e limites.**
- [ ] **Passo 2: executar e confirmar falha antes da implementação.**
- [x] **Passo 3: implementar o helper e o motor Qt Multimedia, validando formato e tamanho dos buffers antes de convertê-los em mono.**
- [x] **Passo 4: executar testes unitários e compilar com Qt 6.8+.**
- [x] **Passo 5: verificar no código que QAudioBufferOutput está conectado ao QMediaPlayer e que os erros são emitidos sem inserir texto na janela.**

### Tarefa 3: Entrada por arrastar e soltar, atalhos e espectro visual

**Arquivos:**
- Criar: `qml/components/SpectrumVisualizer.qml`
- Modificar: `qml/Main.qml`

**Interface e comportamento:**
- `SpectrumVisualizer` recebe uma lista de 48 magnitudes e desenha barras sem texto ou controles.
- `DropArea` aceita URLs locais de arquivos; ao receber um arquivo válido chama `AudioEngine.load(url)`.
- Espaço chama `togglePlayback()`; seta direita chama `seekBy(5000)`; seta esquerda chama `seekBy(-5000)`.
- Não desenhar controles, título, nome da faixa, barra de progresso, duração, posição, volume ou mensagens de estado.
- Manter janela sem decoração e proporção inicial 16:9; não prometer bloqueio rígido de proporção sem validação no compositor.

- [ ] **Passo 1: criar verificações automatizadas disponíveis para o componente visual e registrar o contrato de ausência de controles; se teste QML exigir ambiente gráfico, executá-lo com Qt Quick Test em modo apropriado.**
- [ ] **Passo 2: confirmar que a verificação falha antes de criar o componente.**
- [x] **Passo 3: implementar barras reativas, DropArea e atalhos sem elementos de interface de player.**
- [x] **Passo 4: compilar a aplicação e executar o smoke test de inicialização QML em ambiente offscreen.**
- [ ] **Passo 5: conferir visualmente que a janela contém somente o espectro e nenhum elemento de controle.**

### Tarefa 4: CI, documentação e verificação final

**Arquivos:**
- Criar: `.github/workflows/linux-build.yml`
- Modificar: `README.md`

- [x] **Passo 1: documentar no README os requisitos Qt 6.8+, pacote Qt Multimedia, comportamento sem controles e atalhos.**
- [x] **Passo 2: criar CI Linux que instale Qt 6.8+ com Qt Multimedia e Qt Test, configure CMake, compile e execute os testes.**
- [x] **Passo 3: validar a sintaxe do workflow e a configuração CMake; executar CI se a execução estiver disponível.**
- [x] **Passo 4: registrar separadamente o que foi verificado remotamente e o que ainda exige teste manual no CachyOS, Wayland e X11.**

---

## Revisão final

- Confirmar que nenhum controle visual ou barra de progresso foi introduzido.
- Confirmar que a FFT recebe buffers decodificados reais e que o QML recebe somente magnitudes normalizadas.
- Confirmar que os atalhos são exatamente Espaço, seta direita +5 s e seta esquerda -5 s.
- Confirmar que trocar o arquivo substitui a fonte atual.
- Confirmar que os testes automatizados e a compilação têm resultados registrados.
- Testes manuais de áudio, formatos e comportamento da janela no CachyOS permanecem pendentes até serem executados nesse ambiente.
