# Projeto de áudio e visualização — Kaleido Player

**Data:** 2026-12-18  
**Estado:** aprovado; implementação inicial concluída e validada por CI remoto. Testes reais de reprodução e comportamento no desktop ainda pendentes.

## Objetivo

Transformar a estrutura inicial do Kaleido Player em uma ferramenta visual para criar e gravar vídeos musicais. O aplicativo reproduz uma faixa local e exibe somente a composição visual; não deve parecer um reprodutor convencional durante a gravação.

## Requisitos aprovados

- Qt 6.8 ou superior, C++17, Qt Quick/QML e CMake.
- Reprodução de arquivos de áudio locais iniciada ao arrastar e soltar na janela.
- Arrastar outro arquivo substitui a faixa atual e inicia a nova reprodução.
- Nenhum controle, texto de estado, título de faixa, barra de progresso ou indicador de reprodução visível na composição.
- Atalhos invisíveis: Espaço alterna reproduzir/pausar; seta direita avança 5 segundos; seta esquerda retrocede 5 segundos.
- Janela sem decoração do sistema e proporção de apresentação 16:9, com comportamento a validar no KDE Plasma Wayland e X11.
- O sinal decodificado deve alimentar uma análise FFT real; não serão usadas animações aleatórias para simular áudio.
- A visualização inicial será um espectro de frequências com bandas de graves, médios e agudos, suavização temporal e atualização adequada à renderização.

## Abordagens consideradas

1. **Qt Multimedia + QAudioBufferOutput (escolhida):** QMediaPlayer reproduz, QAudioOutput envia o som ao dispositivo e QAudioBufferOutput entrega buffers decodificados para análise. Integra-se à stack Qt já existente e foi criada para casos como visualização de áudio. A saída de buffers requer Qt 6.8+ e o backend FFmpeg.
2. **GStreamer diretamente:** oferece controle amplo sobre pipeline e análise, mas adiciona integração e dependências específicas sem necessidade nesta primeira etapa.
3. **FFmpeg diretamente:** oferece controle de decodificação, mas exigiria construir e manter mais infraestrutura de reprodução que já existe no Qt Multimedia.

## Arquitetura

- **AudioEngine (C++/QObject):** controla QMediaPlayer, QAudioOutput e QAudioBufferOutput; expõe operações de carregar, tocar/pausar, seek relativo e estado técnico necessário à interface, sem expor controles visuais.
- **AudioSpectrumAnalyzer (C++):** converte amostras dos buffers em mono, aplica janela Hann, executa FFT radix-2 e agrega magnitudes em bandas logarítmicas. Publica valores normalizados e suavizados para a interface.
- **QML:** recebe somente os valores do espectro e desenha a visualização. Não contém botões, barra de progresso, rótulos ou controles de reprodução.
- **Entrada:** DropArea recebe URLs locais de arquivos; arquivos não locais ou sem áudio devem produzir erro técnico/log sem inserir mensagens na composição visual.
- **Atalhos:** ações de teclado ficam invisíveis e não desenham elementos na janela.

## Limites e não objetivos desta etapa

- Não implementar letras, capas, metadados visíveis, playlists, biblioteca musical, seleção de volume ou controles na tela.
- Não implementar ainda múltiplos temas de visualização, shaders customizados ou gravação/captura de vídeo dentro do próprio aplicativo.
- Não prometer proporção de janela rigidamente imposta pelo compositor; implementar o melhor comportamento possível e documentar limitações observadas.
- Não declarar suporte universal a formatos sem testes reais. A compatibilidade depende do backend FFmpeg e dos codecs disponíveis.

## Verificação

- Testes unitários do analisador: silêncio, senoide em frequência conhecida, entrada inválida e limites de normalização.
- Testes de integração/build para a ligação Qt Multimedia, carregamento de arquivo, substituição de faixa e atalhos de seek.
- Compilação automatizada em Linux com Qt 6.8+.
- Teste manual final no CachyOS/KDE Plasma, Wayland e X11, pois o ambiente local do usuário e os comportamentos do compositor não podem ser validados apenas pelo GitHub.

## Riscos conhecidos

- QAudioBufferOutput só funciona com o backend FFmpeg; a disponibilidade efetiva do plugin precisa ser verificada no ambiente Linux.
- Os buffers podem chegar em blocos e com latência própria de bufferização; o desenho deve consumir o espectro suavizado sem bloquear a thread de interface.
- Os formatos de amostra podem variar. A camada de entrada deve validar QAudioFormat antes de interpretar os dados.
