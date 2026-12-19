# Projeto de áudio e visualização — Kaleido Player

**Data:** 2026-12-19  
**Estado:** especificação aprovada; recursos adicionais descritos abaixo ainda precisam de implementação e validação.

## Objetivo

Kaleido é uma ferramenta visual minimalista para criar e gravar vídeos musicais a partir de arquivos de áudio locais. A música é reproduzida enquanto a aplicação gera visualizações reativas ao sinal real. A composição deve continuar imersiva, sem aparência de reprodutor convencional.

## Requisitos-base

- A janela principal deve abrir e permanecer em **1920 × 1080 pixels físicos (Full HD, 16:9)**. A implementação converte o alvo para coordenadas Qt com base no device-pixel ratio da tela e fixa dimensões mínimas e máximas iguais, sem permitir redimensionamento para HD ou outra resolução.

- Qt 6.8 ou superior, C++17, Qt Quick/QML, Qt Multimedia, CMake e Qt Test.
- Reprodução de arquivos locais por arrastar e soltar; um novo arquivo substitui o atual e inicia a reprodução.
- O sinal decodificado alimenta análise FFT real; não usar aleatoriedade ou animação temporal como substituto de resposta ao áudio.
- Análise atual de 48 bandas logarítmicas, com magnitudes normalizadas e suavizadas.
- Atalhos invisíveis: Espaço alterna reproduzir/pausar; seta direita avança 5 segundos; seta esquerda retrocede 5 segundos.
- A janela principal mantém composição limpa, sem controles tradicionais, texto de estado, título de faixa, barra de progresso, volume ou indicadores de reprodução.
- Capa e letras sincronizadas já existentes devem continuar funcionando quando exibidas, sem serem quebradas pelos novos visualizadores.
- Gravação de vídeo continua sendo responsabilidade de software externo.

## Visualizadores aprovados

A aplicação deve disponibilizar seis modos selecionáveis:

1. **Spectrum Bars:** barras verticais do espectro atual.
2. **Radial Spectrum:** bandas distribuídas em forma circular.
3. **Waveform:** forma de onda construída a partir de amostras decodificadas reais.
4. **Organic Flow:** faixas finas, curvas e irregulares que fluem, se cruzam e ondulam como fitas luminosas.
5. **Liquid Pulse:** massas ou campos de luz líquidos/plasmáticos que se deformam, expandem e pulsam com a música.
6. **Particle Ribbons:** fios luminosos e partículas com rastros e trajetórias orgânicas, cuja velocidade, densidade e intensidade reagem ao áudio.

Os três estilos novos devem ter identidade visual distinta e movimento musicalmente expressivo. Graves, médios, agudos e energia geral devem contribuir de maneira diferenciada para o movimento, brilho, deformação ou densidade. Evitar um simples efeito de volume aplicado a toda a cena.

## Sistema compartilhado de cores

Todos os seis visualizadores devem usar um sistema comum de cores, de modo que o usuário possa mudar a paleta sem perder a seleção de visualizador.

### Modos de cor

- **Sólida/monocromática:** uma cor predominante para todo o efeito, incluindo azul, vermelho, branco, verde, amarelo, roxo, ciano e seletor de cor personalizada. Brilho e intensidade podem variar com o áudio, mas a matiz escolhida permanece.
- **RGB animado / color cycling:** transição contínua e suave entre cores ao longo do tempo, sem flashes ou cortes abruptos. Permitir ajuste da velocidade.
- **Multicolorido simultâneo:** duas ou mais cores visíveis ao mesmo tempo em diferentes partes ou camadas da visualização. Exemplo de paleta: vermelho, amarelo e verde juntos; também permitir arco-íris.
- **Gradiente personalizado:** mistura contínua entre duas ou mais cores definidas pelo usuário, com paletas prontas e possibilidade de personalização.

### Controles de cor

- Modo de cor.
- Cor sólida principal ou seleção de paleta.
- Paletas predefinidas e personalizadas, incluindo combinações multicoloridas.
- Velocidade de transição para modos animados.
- Intensidade/brilho do efeito.
- As alterações devem ser refletidas imediatamente em todos os visualizadores, sem reiniciar a reprodução.

## Janela de configurações independente

- Configurações devem abrir em uma **janela separada, flutuante e não modal**, não como diálogo bloqueante nem painel preso à janela principal.
- Usuário pode mover, redimensionar e posicionar a janela ao lado da visualização, inclusive em outro monitor quando disponível.
- Janela principal e janela de configurações permanecem abertas e interativas simultaneamente.
- Fechar as configurações não fecha o Kaleido, não interrompe o áudio nem remove o estado atual.
- Reabrir configurações conserva os valores selecionados durante a sessão.
- Cada ajuste é aplicado instantaneamente: visualizador, modo de cor, cor, paleta, velocidade, intensidade e demais parâmetros visuais.
- O painel serve para comparar escolhas enquanto a música toca; não deve exigir botão Aplicar ou confirmação.
- Usar estado/configuração compartilhado e reativo entre QML windows. Evitar duplicação de valores ou dessincronização.
- A janela de configurações pode conter controles; a restrição de interface minimalista aplica-se à composição visual principal.

## Arquitetura e abordagem técnica

- **AudioEngine (C++/QObject):** reprodução, buffers decodificados e propriedades de áudio.
- **AudioSpectrumAnalyzer (C++):** conversão para mono, janela Hann, FFT e bandas logarítmicas; expor também valores agregados/suavizados de graves, médios, agudos e energia/ataque necessários aos novos efeitos.
- **QML/Qt Quick:** visualizadores recebem dados de áudio e estado visual compartilhado; a renderização deve ser eficiente e evitar milhares de objetos QML individuais.
- **Shaders GLSL / ShaderEffect ou abordagem GPU equivalente:** preferidos para Organic Flow e Liquid Pulse, e avaliados para Particle Ribbons, por permitirem geração procedural e animação em tempo real. Confirmar compatibilidade com a versão de Qt Quick e backend gráfico usados pelo app.
- **SettingsWindow:** janela QML separada, não modal, ligada ao mesmo objeto de estado/configuração usado pela Main.
- Manter a lógica de análise de áudio fora dos componentes visuais e os controles fora da janela principal.

## Qualidade, performance e comportamento

- Atualização fluida em tempo real, sem bloquear áudio ou interface.
- Testar performance e qualidade no Linux com GPU disponível; não assumir compatibilidade perfeita com todos os drivers/backends sem verificação.
- Evitar flashes, mudanças abruptas de cor, flicker, aliasing excessivo ou saturação que torne letras/capa ilegíveis.
- Quando capa e letras estiverem ativas, os visualizadores devem respeitar o layout existente e permitir uma composição legível; prever opção de visualização em tela cheia quando aplicável.
- Novas opções devem ser acessíveis pela janela de configurações independente, com preview instantâneo.
- Não introduzir controles de player, progresso ou metadados na composição principal.

## Etapas de implementação sugeridas

1. Rever estado atual da branch e estabilizar os três visualizadores existentes, configuração atual e CI.
2. Introduzir modelo de estado visual compartilhado (visualizador, paleta, modo de cor, velocidade e intensidade) e cobertura de testes/validação.
3. Extrair controles para janela de configurações separada, não modal, com sincronização instantânea.
4. Implementar modo de cor sólida e aplicar em todos os visualizadores.
5. Implementar RGB suave, gradiente personalizado e multicolorido simultâneo com paletas.
6. Implementar Organic Flow e integrar análise de graves/médios/agudos e parâmetros compartilhados.
7. Implementar Liquid Pulse e validar performance/legibilidade.
8. Implementar Particle Ribbons e validar densidade, suavidade e custo gráfico.
9. Atualizar documentação/README, atalhos se necessário, testes e CI.
10. Realizar teste visual e de áudio no CachyOS/KDE, Wayland e X11; registrar explicitamente o que foi ou não verificado.

## Verificação

- Testes unitários para agregados de áudio, estado de configuração e transições/valores limitados.
- Teste QML/smoke para seis seleções de visualizador, modos de cor e janela independente.
- Verificar alterações instantâneas sem reiniciar playback.
- Verificar que fechar/reabrir configurações preserva valores da sessão e não fecha o app.
- Build Linux e CI; inspeção manual no desktop para arte, performance, interação com duas janelas e comportamento multi-monitor.
- Não declarar teste local no CachyOS, Wayland, X11 ou multi-monitor sem executá-lo.

## Riscos e limites

- QAudioBufferOutput requer backend FFmpeg e Qt 6.8+.
- Compatibilidade de shaders depende do backend gráfico e versão Qt Quick.
- Multicolorido, gradientes e efeitos orgânicos precisam de cuidado com contraste, custo GPU e consistência entre modos.
- Window management multi-monitor pode variar entre Wayland, X11 e compositores.
- Suporte a formatos de áudio depende de backend e codecs.
