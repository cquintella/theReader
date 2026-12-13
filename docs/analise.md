# Análise de requisitos

Estado: em elaboração. Esta análise complementa a [especificação](especificacao.md); não congela requisitos nem aprova o escopo de uma versão.

## Decisões já registradas

- Núcleo em Rust independente da interface; primeira interface nativa para macOS.
- Licença do projeto: Mozilla Public License 2.0 (MPL-2.0).
- Waterfall com Modelo V, requisitos rastreáveis e escopo fechado por versão após aprovação.
- Tauri e Windows nativo são possibilidades para versões futuras. O mecanismo de extensão e os contratos de interface ainda dependem de projeto e aprovação.

## Pontos para decisão

1. **Escopo da primeira versão.** TODO: selecionar os requisitos e critérios de aceite que entram na versão inicial. Recomenda-se definir um fluxo completo de abertura, leitura, navegação e retomada; decidir separadamente voz, tradução e provedores de IA.
2. **Compatibilidade editorial.** TODO: delimitar versões de EPUB e variantes de MOBI, layout fixo, DRM e escrita da direita para a esquerda. Validar com livros reais de procedência e edição registradas.
3. **Interface macOS e ligação com Rust.** TODO: avaliar alternativas de toolkit nativo e integração com o núcleo, incluindo acessibilidade, distribuição e manutenção, antes de escolher.
4. **Dependências e conteúdo de terceiros.** TODO: avaliar bibliotecas, fontes, modelos e respectivas condições de distribuição e compatibilidade com a MPL-2.0.
5. **Plataformas e distribuição.** TODO: definir versões de macOS e arquiteturas suportadas, forma de instalação e requisitos de assinatura e distribuição.
6. **Posição e paginação.** TODO: especificar identificação de edição e âncoras em conteúdo não textual, resolução de âncoras inválidas e regras quando o livro muda. Definir como o total de páginas e o salto funcionam durante cálculo e rolagem contínua.
7. **Tradução e voz.** TODO: decidir escopo, persistência, idiomas e critérios de qualidade; avaliar serviços e motores com execução real. Esclarecer se há necessidade de integração direta com o aplicativo ChatGPT além da API OpenAI.
8. **Desempenho e acessibilidade.** TODO: definir máquina de referência, metas mensuráveis, contraste e critérios de aceitação após avaliação; executar teclado e VoiceOver em condições documentadas.

## Rastreabilidade inicial

Os cenários detalhados estão na especificação. Nenhuma verificação foi executada nesta fase.

| Requisitos | Verificação de aceitação planejada | Situação |
| --- | --- | --- |
| RF01, RF10, RF11 | Abrir edição real por Finder, Calibre e CLI; recuperar posição e verificar integridade do original. | TODO: definir corpus e escopo da versão. |
| RF02–RF04 | Exercitar combinações de composição e movimento, navegação e repaginação preservando o trecho. | TODO: resolver casos de fronteira e critérios de paginação. |
| RF05–RF06 | Alterar aparência e recuperar comandos por teclado em janela e tela cheia. | TODO: definir critérios mensuráveis de acessibilidade. |
| RF07 | Controlar narração e verificar ordem de leitura com VoiceOver. | TODO: decidir inclusão e motor. |
| RF08–RF09 | Traduzir intervalo, cancelar e retomar; verificar consentimento e disponibilidade offline da leitura. | TODO: decidir inclusão e provedores. |
| RNF01–RNF03 | Verificar isolamento do núcleo, identidade visual e acessibilidade da interface aprovada. | TODO: definir contratos, métricas e ambientes. |

## Próxima etapa

Definir o escopo da primeira versão e resolver as ambiguidades que alteram seus critérios de aceite antes de congelar a especificação e avançar ao projeto arquitetural.
