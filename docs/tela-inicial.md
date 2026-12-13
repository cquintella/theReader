# Tela inicial de leitura — proposta

Estado: interface inicial aprovada por Carlos. Validação de acessibilidade com teclado e VoiceOver continua pendente.

Ao iniciar sem livro, a janela apresenta uma área de leitura limpa, o nome TheReader e a ação **Abrir livro…**. Após abrir um arquivo, o conteúdo ocupa a área principal, com margens generosas e uma barra discreta para índice, navegação, marcações, aparência e menu. O menu pode ser aberto e fechado pelo atalho configurado em Preferences. Os estados de carregamento, erro e ausência de livro devem ser acessíveis por teclado e VoiceOver.

A ajuda do aplicativo será apresentada em HTML. TODO: definir conteúdo, navegação e mecanismo de apresentação local na escolha da interface nativa.

## Diretrizes de usabilidade para macOS

- Usar janela redimensionável, controles de janela nativos e suporte a tela cheia. Evitar diálogos desnecessários na leitura.
- Manter os comandos na barra de menus do sistema mesmo quando a barra de ferramentas ou o menu de leitura estiverem ocultos; apresentar na barra somente ações frequentes.
- Expor nomes e estados acessíveis, ordem de foco coerente e operação por teclado. Restaurar o foco depois de fechar painéis ou diálogos; validar com VoiceOver.
- Usar controles e comportamentos familiares ao macOS, rótulos claros, contraste adequado e preferências de acessibilidade do sistema. Não depender apenas de cor para comunicar estados.
- Exibir ajuda HTML navegável por teclado, com estrutura semântica e conteúdo legível; TODO: definir disponibilização offline e forma de apresentação.

Referências: [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos/), [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars), [The menu bar](https://developer.apple.com/design/human-interface-guidelines/the-menu-bar) e [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility).

Não há livro, dados de biblioteca ou funcionamento de leitura implementados. A especificação e o escopo da versão permanecem em elaboração.
