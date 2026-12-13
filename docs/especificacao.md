# TheReader — requisitos e projeto com Modelo V

> Base de trabalho; escopo da primeira versão ainda não aprovado. Fonte: https://chatgpt.com/space/page_96c554f85dac8191a349f186ffd580c1

O TheReader é um leitor gráfico nativo para macOS, em Rust, com núcleo portável. Uma pessoa deve conseguir abrir um livro pelo Calibre, ler em duas páginas, passar para uma página com rolagem contínua e retomar o mesmo trecho ao reabrir o arquivo. A leitura básica funciona offline, sem conta ou modelo de IA.

# Requisitos do produto

Carlos aprovou o Waterfall com Modelo V, a interface gráfica plugável e a identidade visual original. Os requisitos RF descrevem o escopo solicitado. A primeira interface será nativa para macOS. A seleção de funcionalidades da primeira versão ainda depende da aprovação da especificação.

## Leitura e navegação

**RF01 · Abrir e visualizar.** Abrir EPUB e MOBI pelo diálogo nativo, Finder, linha de comando e Calibre. Preservar a ordem de leitura, títulos, imagens, links, notas e índice disponíveis. Manter o arquivo original intacto.

**RF02 · Composição e movimento.** Oferecer dois controles independentes em Visualização. O primeiro seleciona uma ou duas páginas lado a lado. O segundo seleciona leitura paginada ou contínua. Permitir as quatro combinações em janela e tela cheia.

**RF03 · Navegar.** Avançar ou voltar uma página, avançar ou voltar dez páginas, abrir o índice hierárquico e ir à página escolhida. O diálogo “Ir para a página X de Y” mostra a posição atual, aceita inteiros de 1 a Y e explica erros sem fechar ou deslocar a leitura.

**RF04 · Repaginar.** Recalcular quebras e total ao abrir o livro, trocar fonte ou tamanho, alterar a área útil, mudar a composição ou ajustar espaçamentos. Preservar o trecho ativo durante a mudança.

**RF05 · Personalizar.** Selecionar família, tamanho e cores de texto e fundo. Incluir temas claro, escuro, sépia e console com verde sobre preto. Suportar fontes do Google Fonts instaladas localmente. Oferecer prévia e restauração do padrão.

**RF06 · Imersão.** Permitir tela cheia e janela com barra de ferramentas visível ou oculta. Manter comandos acessíveis pelos menus e teclado nos dois estados. Usar ícones acompanhados de descrição, atalho e nome acessível.

**RF12 · Marcadores.** Criar e remover marcadores associados a trechos específicos do livro por âncoras persistentes. Listar os marcadores de um livro e navegar ao trecho correspondente. Preservar os marcadores ao fechar e reabrir o aplicativo e ao repaginar.

**RF13 · Destaques.** Permitir selecionar e destacar trechos do livro, listar e remover os destaques e navegar ao trecho correspondente. Persistir os destaques entre sessões e preservá-los ao repaginar, sem modificar o arquivo original.

**RF14 · Anotações.** Criar, editar, consultar e remover anotações em Markdown associadas a trechos do livro. Listar as anotações e navegar ao trecho correspondente. Persistir o conteúdo Markdown e a associação entre sessões, sem modificar o arquivo original.

**RF15 · Significado de palavras.** Permitir selecionar uma palavra no livro e consultar seu significado, mantendo o contexto da leitura. TODO: definir fonte do dicionário, idiomas, comportamento offline e tratamento de palavras não encontradas.

**RF16 · Sincronização com Calibre.** Sincronizar automaticamente e nos dois sentidos marcadores, destaques e anotações entre o TheReader e o Calibre. A abertura como visualizador externo está definida em RF10. TODO: validar a interface JSON do Calibre 9.20, a compatibilidade das âncoras e a fidelidade do Markdown com livros reais. A posição de leitura permanece local na primeira versão. Identidade, pareamento e política de conflitos seguem [Âncoras e marcações](ancoras-e-marcacoes.md).

**RF17 · Atalhos personalizáveis.** Permitir consultar e alterar os atalhos de teclado dos comandos do aplicativo em Preferences e restaurar os padrões. Persistir as alterações entre sessões; identificar conflitos entre comandos e informar quando uma combinação não puder ser utilizada. Manter os comandos acessíveis por menus e tecnologias assistivas.

**RF18 · Ajuda.** Disponibilizar a ajuda do aplicativo em HTML. TODO: definir conteúdo, acesso offline, navegação e apresentação na interface nativa.

**RF19 · Caderno de leitura.** Reunir destaques e anotações de um livro em um documento Markdown e exportá-lo com referências à edição e a cada trecho. Permitir escolher um destino em um vault do Obsidian. TODO: definir o formato do link e o comportamento para âncoras que não possam ser recuperadas.

**RF20 · Citações rastreáveis.** Copiar uma passagem com autor, título, edição e localização disponíveis. Identificar quando o livro não fornecer a página impressa, sem inventá-la. TODO: definir os formatos de citação e os metadados mínimos.

**RF21 · Menu contextual de leitura.** Ao clicar com o botão secundário em uma palavra ou trecho selecionado, apresentar junto ao ponto de interação comandos para consultar o dicionário do computador ou um dicionário web, criar marcador e criar anotação. Marcadores e anotações aceitam palavras e trechos selecionados. TODO: validar idiomas e resultados dos dicionários.

## Voz e inteligência artificial

**RF07 · Ouvir.** Ler em voz alta a partir da posição atual ou seleção. Oferecer voz, idioma, velocidade, pausa, retomada, parada e deslocamento por frase. Destacar a frase falada e permitir desligar o acompanhamento visual.

**RF08 · Traduzir.** Traduzir a página atual ou o livro inteiro para o idioma escolhido. Permitir consultar o original a qualquer momento, acompanhar o avanço, cancelar e retomar trabalhos longos.

**RF09 · Usar LLMs.** Oferecer integração com modelos da OpenAI, Ollama e llama.cpp. Exibir provedor, modelo e destino dos dados antes do envio. Manter a leitura disponível quando o serviço estiver ausente.

## Integração e automação

**RF10 · Usar como visualizador externo.** Registrar o aplicativo para EPUB e MOBI no macOS. O usuário escolhe o TheReader como padrão e desmarca esses formatos no visualizador interno em Preferências → Interface → Comportamento do [Calibre](https://manual.calibre-ebook.com/en/gui.html). Validar a abertura com o TheReader fechado e já aberto, sem modificar a biblioteca.

**RF11 · Iniciar pelo terminal.** Aceitar caminho do livro, opções de apresentação, página inicial, `-v` para diagnóstico, `-V` para versão e `--help` com finalidade, sintaxe, opções, padrões, exemplos e erros. Ajuda e versão devem funcionar sem abrir janela.

Contrato proposto para a CLI

```sh
thereader --help
thereader -V
thereader -v --layout double --flow paginated --theme sepia "$BOOK"
thereader --layout single --flow continuous --fullscreen --hide-toolbar "$BOOK"
thereader --font "$FONT" --font-size "$SIZE" --page "$PAGE" "$BOOK"
```

As variáveis representam entradas do usuário. Opções da sessão prevalecem sobre preferências por livro, preferências globais e padrões, nessa ordem. Argumento inválido gera diagnóstico em stderr e saída diferente de zero. A opção de página espera a paginação válida. O modo verboso omite conteúdo do livro e credenciais.

# Análise e ampliação dos requisitos

## O que conta como página

A página é uma unidade de texto calculada para a área útil e a tipografia atuais. A dupla é um conjunto de duas páginas consecutivas. A posição persistida identifica o livro, a seção, o bloco e o deslocamento no texto. A numeração impressa da edição, quando disponível, aparece com rótulo próprio.

| Composição | Movimento | Comportamento proposto |
| --- | --- | --- |
| Uma página | Paginado | Exibe uma página por vez. Virar substitui a página visível. |
| Duas páginas | Paginado | Exibe uma dupla. Virar mostra a dupla seguinte ou anterior. |
| Uma página | Contínuo | Empilha páginas em uma coluna com rolagem vertical livre e separação discreta. |
| Duas páginas | Contínuo | Empilha duplas verticalmente. A leitura percorre cada dupla antes de descer para a próxima. |

**Navegação precisa.** Separar “Virar dupla” de “Avançar uma página”. O primeiro move duas páginas no modo duplo. O segundo move o foco uma página, inclusive dentro da mesma dupla. Saltos de dez contam páginas individuais. Limitar saltos às extremidades. A última página sem par fica sozinha.

**Página ativa.** O clique, a seleção ou a navegação explícita define o foco. Em rolagem livre, quando a página ativa sai da área visível, usar a página com maior área visível e desempatar pela ordem de leitura. Identificar a ativa na barra de estado e para o VoiceOver. Traduzir página atua somente sobre ela.

**Janela estreita.** Quando a dupla deixar de caber na largura mínima legível, mostrar uma página temporariamente, informar a mudança e restaurar a dupla ao recuperar espaço. Preservar a preferência e o tamanho da fonte. TODO: validar o limite com leitores que usam ampliação.

**Repaginação concorrente.** Capturar o trecho ativo antes de recalcular. Exibir o trecho assim que possível e indicar “Calculando páginas” enquanto o total estiver pendente. Descartar resultados de configurações anteriores. Atualizar o diálogo de salto se o total mudar e pedir nova confirmação caso a página fique inválida.

## Compatibilidade editorial

Começar com EPUB de texto fluido e MOBI sem DRM. Distinguir arquivo danificado, variante incompatível e conteúdo protegido. Informar o motivo e permitir abrir outro livro. TODO: delimitar versões de MOBI, EPUB de layout fixo e direção de leitura da direita para a esquerda com exemplares reais antes de anunciar suporte.

Ampliar a leitura com busca textual, marcadores, histórico de retorno após links e notas, margens, entrelinha e largura de coluna. Se faltar índice, oferecer a lista de seções disponíveis. Se faltar uma fonte, preservar a preferência e indicar a substituição. Catálogo e download do Google Fonts ficam para uma etapa posterior, mediante ação explícita.

## Tradução vinculada ao original

Ao iniciar a tradução de página, capturar o intervalo original e identificar a operação por esse intervalo. Uma mudança de janela durante a tradução mantém o resultado ligado ao texto solicitado. Exibir o resultado em painel com retorno ao original.

Para o livro, dividir por seção e parágrafo, respeitar os limites do modelo e persistir o progresso localmente. Identificar cada resultado por edição, trecho, idioma, provedor, modelo e configuração. Retomar apenas segmentos pendentes ou com erro. Preservar títulos e links. Permitir apagar as traduções locais.

Antes de enviar conteúdo a um serviço remoto, mostrar escopo e destino, informar possível cobrança e solicitar consentimento. Nunca trocar automaticamente um provedor local por um remoto. A proposta para ChatGPT usa a API da OpenAI, com [cobrança separada da assinatura](https://help.openai.com/en/articles/9039756-managing-billing-for-chatgpt-and-the-api-platform). TODO: confirmar se também é necessária integração direta com o aplicativo ChatGPT.

Como expansão, permitir perguntas sobre uma seleção ou capítulo. Mostrar os trechos usados e permitir voltar a eles. Se não houver passagem de apoio, indicar a limitação. Começar pelo contexto escolhido pelo leitor, sem indexar automaticamente a biblioteca.

# Filosofia de produto

**Usabilidade.** Abrir diretamente no texto e recuperar a última posição. Dar destaque a abrir, índice, navegação, aparência e voz. Manter tradução e configurações avançadas disponíveis sem ocupar a área de leitura. Permitir desfazer alterações de aparência e recuperar a barra pelo menu Visualização.

**Acessibilidade.** Expor títulos, parágrafos, links, imagens com descrição disponível e controles na ordem de leitura. Garantir operação por teclado, foco visível, retorno do foco ao fechar diálogos, contraste verificável e indicação de estado além da cor. Respeitar redução de movimento. Validar com VoiceOver mesmo quando o narrador estiver desligado. Evitar que duas vozes iniciem ao mesmo tempo.

**Hacker e KISS.** Cada comando tem uma única regra, acionada por menu, barra, teclado ou CLI quando aplicável. Preferências legíveis, documentadas e restauráveis. Adicionar interfaces de extensão quando houver um consumidor concreto. Começar por provedores de tradução e voz, sem criar um sistema geral de plugins.

**Open source.** Publicar código, instruções de compilação, contratos, exemplos de configuração, guia de contribuição e critérios de teste. O projeto utiliza a Mozilla Public License 2.0 (MPL-2.0). Manter modelos, fontes e livros separados da distribuição até verificar as licenças.

**Leveza.** Carregar voz neural e LLM apenas sob demanda. Medir tempo até a primeira página legível, latência de virada, tempo até estabilizar o total, pico de memória e CPU em repouso. Registrar hardware, macOS, edição, modo de leitura e cache frio ou quente. TODO: estabelecer orçamentos após medir o protótipo no Mac de referência.

## Voz local gratuita

Usar as vozes disponíveis no macOS como opção inicial e avaliar dois motores locais posteriores ao [Kokoro 1.0 de janeiro de 2025](https://huggingface.co/hexgrad/Kokoro-82M/blob/fb9bdd77c9a90ae80d716225688eec01f939a783/README.md). O objetivo é oferecer narração sem tarifa por caractere e sem conexão após a instalação dos recursos.

**[Supertonic 3](https://huggingface.co/Supertone/supertonic-3/blob/main/README.md)** é o primeiro candidato para avaliar consumo e latência. Usa ONNX Runtime local e declara português genérico. Os pesos usam OpenRAIL-M. Validar pronúncia brasileira e condições de redistribuição.

**[Chatterbox Multilingual PT BR](https://huggingface.co/ResembleAI/Chatterbox-Multilingual-pt-br)** oferece um modelo específico para português brasileiro sob licença MIT. Avaliar naturalidade e custo de execução no mesmo equipamento.

Comparar os motores com as mesmas passagens reais de prosa, diálogo e texto técnico em português. Registrar tempo até o primeiro áudio, memória, pausas indevidas, omissões, repetições, pronúncia de siglas e avaliação dos ouvintes. Testar mudança de capítulo e pausa durante a repaginação. A escolha depende desses resultados.

# Arquitetura com interface plugável

Um aplicativo modular com núcleo em Rust. O domínio representa publicação, seção, posição, intervalo, página e dupla. A aplicação coordena abertura, navegação, preferências, tradução e narração. A interface nativa recebe comandos e apresenta o estado. Adaptadores atendem às necessidades concretas de leitura de formatos, layout, armazenamento, voz e modelos.

O núcleo recebe do mecanismo de layout o mapeamento entre intervalos e páginas. Ele desconhece os tipos gráficos do macOS. Assim, uma futura interface em outra plataforma poderá reutilizar navegação, progresso e regras de tradução mesmo que as quebras de página mudem.

**RNF01 · Independência da interface.** Tauri, macOS nativo e Windows nativo são opções de apresentação intercambiáveis. Cada interface envia comandos ao núcleo Rust e apresenta o estado retornado. Janelas, eventos de plataforma e acessibilidade nativa ficam no adaptador. O núcleo deve compilar e ser testado sem dependências desses frameworks. A primeira interface será nativa para macOS; Tauri e Windows nativo ficam para versões futuras. O mecanismo de carregamento fica para o projeto arquitetural.

## Identidade visual e interação

**RNF02 · Arte original.** Desenhar os ícones, símbolos e demais elementos gráficos próprios do TheReader. Usar uma família vetorial com proporções, traços, cantos e alinhamento óptico consistentes. Manter os originais editáveis no projeto. Evitar emojis, fontes de ícones e pacotes prontos como arte final. Preservar os controles de janela e diálogos padrão de cada sistema.

**RNF03 · Interface moderna.** Dar prioridade ao texto com margens generosas, hierarquia tipográfica clara e barra compacta que possa ser ocultada. Agrupar os comandos por tarefa. Em janelas estreitas, recolher ações secundárias em um menu acessível. Usar foco visível, rótulos acessíveis e estados distinguíveis sem depender apenas da cor.

**Direção visual da leitura.** Adotar uma interface minimalista inspirada na experiência de leitura do Apple Books: texto como elemento principal, controles discretos e espaço de leitura livre de distrações. Manter identidade gráfica própria, os modos de composição e rolagem, acesso a marcações e comandos por teclado e tecnologias assistivas. Validar a proposta visual antes da implementação.

**Atalho do menu.** Por padrão, `Command + Shift + M` alterna entre abrir e fechar o menu de leitura quando o aplicativo está ativo; o atalho pode ser alterado em Preferences. TODO: verificar conflitos com atalhos configurados no macOS e manter o comando acessível pelo menu do aplicativo.

**Desenhos para validação.** Representar página única por uma folha e dupla por duas folhas com uma lombada central. Para leitura contínua, mostrar duas folhas empilhadas com a segunda parcialmente visível. Para leitura paginada, mostrar uma folha com canto virado. Manter os dois seletores independentes. Validar protótipos em janela e tela cheia antes de aprovar o projeto visual.

# Metodologia de desenvolvimento

**Waterfall com Modelo V.** A versão começa com a definição do escopo e termina com a homologação e a distribuição. Cada fase exige evidências e aprovação antes da próxima. Após o congelamento, alterações exigem análise de impacto, aprovação e atualização dos requisitos e testes afetados. Novas ideias ficam para outra versão por padrão.

## Fases e verificações correspondentes

1. **Requisitos e aceitação.** Aprovar e congelar a especificação da versão. Associar cada requisito a um cenário de aceite que será executado na homologação.

2. **Análise e testes de sistema.** Resolver ambiguidades e riscos de viabilidade. Definir fluxos completos, metas de desempenho e critérios de acessibilidade por plataforma.

3. **Arquitetura e integração.** Aprovar os contratos entre núcleo, interfaces e serviços. Planejar os testes de integração para cada adaptador incluído na versão.

4. **Projeto detalhado e testes unitários.** Especificar algoritmos, estados, invariantes e casos de fronteira. Vincular cada regra aos respectivos testes.

5. **Implementação e validação.** Implementar o projeto aprovado. Executar testes unitários, de integração, de sistema e de aceitação, nessa ordem. Registrar falhas, corrigir e repetir as verificações afetadas.

## Critérios de aceite

| Cenário | Evidência esperada |
| --- | --- |
| RF01, RF10 e RF11 | Finder, Calibre e CLI abrem a mesma edição e recuperam o trecho salvo. O arquivo permanece idêntico. |
| RF02 a RF04 | Percorrer as quatro combinações e alterar janela e fonte mantém a passagem ativa visível. Nenhum trecho desaparece ou se repete entre páginas consecutivas. |
| RF03 | Ir à primeira e à última página funciona. Entrada vazia, fracionária ou fora do intervalo mantém o diálogo aberto. Saltar dez perto das bordas respeita os limites. |
| RF05 e RF06 | Aplicar fonte instalada do Google Fonts, ativar console e ocultar a barra. Recuperar controles pelo teclado em tela cheia, com foco anunciado. |
| RF07 | Pausar, mudar a composição e retomar mantém a frase em andamento. O VoiceOver percorre uma dupla em ordem editorial. |
| RF08 e RF09 | Traduzir a segunda página da dupla e redimensionar preserva o intervalo original. Interromper e retomar um livro evita repetir segmentos concluídos. Recusar envio remoto impede a transmissão. |
| RF12 a RF14 | Criar marcador, destaque e anotação Markdown em trechos de um livro real; repaginar, fechar e reabrir. Listar e navegar às passagens; editar a anotação e remover cada marcação. Confirmar que o original permanece intacto. |
| RF15 e RF16 | TODO: definir fonte e idiomas do dicionário. Em instalação real do Calibre, criar, alterar e remover marcações em ambos os aplicativos e verificar sincronização; exercitar conflitos e âncoras não resolvidas sem perda silenciosa. Definir condições e resultados esperados após verificar as interfaces disponíveis. |
| RF17 | Alterar um atalho em Preferences, verificar sua ação, fechar e reabrir o aplicativo, verificar a persistência, identificar conflito com outro comando e restaurar o padrão. |
| RNF01 | Compilar e testar o núcleo sem framework gráfico. Em cada interface da versão, abrir a mesma edição e reproduzir a navegação e a retomada pelo trecho salvo, mesmo com paginações distintas. |
| RNF02 e RNF03 | Conferir a origem dos desenhos, a legibilidade em diferentes escalas de tela e o reconhecimento dos comandos nos quatro temas. Validar foco, teclado e nomes acessíveis em cada interface. |

## Encerramento da versão

Escrever primeiro o teste do comportamento especificado e observar a falha. Implementar o mínimo necessário, executar os testes afetados e refatorar com os testes passando. Usar livros reais com procedência, edição e checksum registrados. Para integrações, usar serviços reais autorizados. Registrar separadamente verificações aprovadas, falhas e verificações não executadas.

Conferir a matriz de rastreabilidade entre requisitos, projeto, testes e resultados. Exigir evidência de todos os critérios de aceite da versão, inclusive teclado e VoiceOver no macOS. Após homologação formal, distribuir o aplicativo com a documentação e registrar o encerramento. Tratar correções posteriores em manutenção.

# Skills de engenharia

Três skills independentes para o TheReader. Cada bloco contém o arquivo completo. Os caminhos sugeridos mantêm a fonte única em `~/.agents/skills/`.

## thereader-lifecycle

`~/.agents/skills/thereader-lifecycle/SKILL.md`

```markdown
---
name: thereader-lifecycle
description: Manage TheReader Waterfall and V-model phases, document decisions or handle a regression.
---
# Waterfall and V-model

1. Read AGENTS.md, identify the approved release scope and current phase. Never infer approval from a proposal.
2. Pair requirements with acceptance tests, system analysis with system tests, architecture with integration tests and detailed design with unit tests. Track requirement IDs through design, checks and evidence.
3. Require evidence and approval before advancing. After scope freeze, defer new features unless Carlos approves a documented change and its impact.
4. Implement the approved design. Reproduce defects with real inputs, run failing regression tests, fix the cause and rerun affected checks.
5. Record actual outcomes and pending checks. Close only after acceptance and authorized distribution. Never infer permission to publish.
```

## thereader-tests

`~/.agents/skills/thereader-tests/SKILL.md`

```markdown
---
name: thereader-tests
description: Design or run TheReader Rust tests and macOS acceptance checks.
---
# Test the reading contract

- Map each check to a requirement and V-model level. Test the Rust core independently and run the same reading workflows on each approved UI adapter.

- Derive expectations from the requirement. Run the new check before implementation and inspect why it fails. Correct the test only if its interpretation was wrong.
- Use real, lawfully available books with recorded source, edition and checksum. Never invent fixtures or results. Do not mock providers. Mark unavailable integrations as unexecuted.
- Test navigation bounds and anchor mapping in Rust. Exercise real file opening, resize, font changes, reopen and cancellation through the application. Wait for observable completion events instead of sleeping.
- Check that the original passage remains visible after reflow. Compare navigation actions across menu, shortcut and toolbar. Verify keyboard and VoiceOver independently of narration.
- Run cargo test from the actual workspace when available. Record commands, exit status, platform, failures and skipped checks. Never claim a provider works based only on another provider.
```

## thereader-review

`~/.agents/skills/thereader-review/SKILL.md`

```markdown
---
name: thereader-review
description: Review TheReader changes against reading, accessibility and performance requirements.
---
# Review the changed workflow

- Check phase approval and requirement traceability. Keep Tauri, native macOS and native Windows dependencies outside the Rust core.

- Limit review to the requested scope. Preserve local changes. Report findings separately from fixes.
- Trace the same command from each entry point. Check focus restoration, page boundaries, stale layout results, cancellation and preservation of the source book.
- For Rust and native boundaries, check ownership, callback lifetime and UI thread requirements. Document invariants before introducing unsafe code.
- Compare startup, memory and reflow measurements only under equivalent conditions. Separate cold and warm runs and identify optional models.
- For each finding give impact, requirement, file and line when applicable, reproduction, observed evidence, cause or TODO, and suggested correction. Separate confirmed failures, pending checks and pre-existing issues.
```
