# Análise de requisitos

Estado: em elaboração. Esta análise complementa a [especificação](especificacao.md); não congela requisitos nem aprova o escopo de uma versão.

## Decisões já registradas

- Núcleo em Rust independente da interface; primeira interface nativa para macOS.
- Licença do projeto: Mozilla Public License 2.0 (MPL-2.0).
- SwiftUI aprovado para a interface nativa macOS; o núcleo permanece em Rust.
- `lib-epub` autorizado para EPUB e Calibre instalado para conversão inicial de MOBI.
- Plataforma inicial: qualquer geração de Apple Silicon e versão mais recente do macOS. TODO: definir a política de atualização do requisito de versão e validar a distribuição na arquitetura Apple Silicon.
- Sincronização automática e bidirecional com Calibre para marcadores, destaques e anotações; detalhes técnicos e viabilidade ainda precisam ser verificados.
- Waterfall com Modelo V, requisitos rastreáveis e escopo fechado por versão após aprovação.
- Tauri e Windows nativo são possibilidades para versões futuras. O mecanismo de extensão e os contratos de interface ainda dependem de projeto e aprovação.

## Pontos para decisão

1. **Escopo da primeira versão.** TODO: selecionar os requisitos e critérios de aceite que entram na versão inicial. Recomenda-se definir um fluxo completo de abertura, leitura, navegação e retomada; decidir separadamente voz, tradução e provedores de IA.
2. **Compatibilidade editorial.** TODO: delimitar versões de EPUB e variantes de MOBI, layout fixo, DRM e escrita da direita para a esquerda. Validar com livros reais de procedência e edição registradas.
3. **Interface macOS e ligação com Rust.** TODO: avaliar alternativas de toolkit nativo e integração com o núcleo, incluindo acessibilidade, distribuição e manutenção, antes de escolher.
4. **Dependências e conteúdo de terceiros.** TODO: avaliar bibliotecas, fontes, modelos e respectivas condições de distribuição e compatibilidade com a MPL-2.0.
5. **Plataformas e distribuição.** TODO: definir como identificar a versão mais recente do macOS e validar o suporte a Apple Silicon, além da forma de instalação e dos requisitos de assinatura e distribuição.
6. **Posição e paginação.** A identidade de edição, a recuperação de âncoras e a persistência estão definidas em [Âncoras e marcações](ancoras-e-marcacoes.md). TODO: definir como o total de páginas e o salto funcionam durante cálculo e rolagem contínua.
7. **Tradução e voz.** TODO: decidir escopo, persistência, idiomas e critérios de qualidade; avaliar serviços e motores com execução real. Esclarecer se há necessidade de integração direta com o aplicativo ChatGPT além da API OpenAI.
8. **Desempenho e acessibilidade.** TODO: definir máquina de referência, metas mensuráveis, contraste e critérios de aceitação após avaliação; executar teclado e VoiceOver em condições documentadas.
9. **Marcações e dicionário.** TODO: definir recursos de visualização Markdown, fonte e idiomas do dicionário e funcionamento offline.
10. **Compatibilidade com Calibre.** TODO: validar a integração bidirecional com o Calibre 9.20 conforme [Âncoras e marcações](ancoras-e-marcacoes.md).

O [manual do calibredb](https://manual.calibre-ebook.com/generated/en/calibredb.html) documenta listagem, exportação e importação de anotações, incluindo marcadores e destaques em uma coleção JSON. O [manual do visualizador](https://manual.calibre-ebook.com/en/viewer.html) descreve destaques com notas. TODO: validar estrutura, fidelidade das âncoras, suporte a Markdown e comportamento de importação em versões reais antes de assumir compatibilidade ou sincronização.

**Verificação local:** `/Applications/calibre.app/Contents/MacOS/calibredb --version` identificou calibre 9.16. A ajuda dessa instalação não lista `list_annotations`, e a tentativa de consultar sua ajuda retornou erro. A documentação online consultada descreve uma versão mais recente; não presumir que a interface de anotações documentada esteja disponível na instalação local. TODO: investigar interfaces suportadas por 9.16 e definir versões mínimas antes de escolher a integração. Nenhum dado da biblioteca foi alterado.

**Atualização da verificação:** após atualização, `calibredb --version` identificou calibre 9.20; `calibredb annotations --help` lista operações de listagem, busca, exportação e importação. A ajuda informa JSON para intercâmbio, importação de uma edição e formato por vez, e mesclagem por UUID para destaques e título para marcadores, com prevalência do timestamp mais recente. A remoção é uma operação separada. Essas regras ainda exigem avaliação de conflitos, exclusões, âncoras e Markdown em dados reais; não foi executada nenhuma operação de leitura ou escrita de anotações da biblioteca.

**Leitura MOBI:** o `ebook-convert` do Calibre 9.20 converteu um arquivo MOBI real da biblioteca, *Neuromancer*, para EPUB temporário com código de saída zero. O conversor informou que uma referência de capa estava ausente e removeu um fragmento de índice. O resultado demonstra conversão neste exemplar, mas a fidelidade visual e a navegação ainda não foram verificadas. TODO: avaliar como informar essas perdas e preservar a posição original para âncoras e sincronização.

**Bibliotecas EPUB em avaliação:** a biblioteca Rust `epub` declara GPL-3.0, informação que não foi considerada na recomendação inicial. A biblioteca `lib-epub` 0.3.3 declara licença MIT e suporte a EPUB 2 e 3, com acesso a metadados, conteúdo e recursos. Essas declarações não substituem validação da biblioteca, de suas dependências e do comportamento com livros reais. TODO: avaliar limites para entradas não confiáveis, índice EPUB 2/3, recursos, licenças transitivas e integração com SwiftUI antes de adotá-la. [epub-rs](https://github.com/danigm/epub-rs), [lib-epub](https://docs.rs/lib-epub/latest/lib_epub/).

Na documentação consultada de `EpubDoc` 0.3.1, a estrutura expõe `spine`, `manifest` e `catalog` e oferece acesso sequencial e por índice. A indicação de criptografia verifica a existência de `encryption.xml`, o que não basta para concluir que o livro tenha DRM. TODO: confirmar essas APIs na versão efetivamente selecionada e verificar a leitura de índice EPUB 2 e EPUB 3 com livros reais. [EpubDoc](https://docs.rs/lib-epub/0.3.1/lib_epub/epub/struct.EpubDoc.html).

**Experimento isolado:** um programa temporário em Rust compilou com `lib-epub` 0.3.3 e abriu dois arquivos reais. Em *The Chicago Manual of Style*, identificou 74 itens de leitura, 50 entradas de índice e 13.599 recursos. No EPUB convertido do MOBI de *Neuromancer*, identificou 44 itens de leitura, 13 entradas de índice e 50 recursos. Em ambos, obteve o primeiro item XHTML. O experimento não verificou renderização, fidelidade das entradas nem navegação e não adicionou a biblioteca ao projeto. Os números dependem dessas edições específicas.

Na continuação do experimento, o acesso por índice percorreu todos os 74 itens do primeiro livro e os 44 do segundo sem retornar ausência de conteúdo. A inspeção do código da biblioteca mostrou que `navigate_by_spine_index` e a navegação sequencial convertem erros de leitura em `None`, indistinguível de determinados limites de navegação; o índice interno é atualizado antes de carregar o recurso. O consumidor precisará tratar falhas explicitamente, por exemplo consultando o item do manifesto com a API que retorna erro, sem assumir que `None` significa apenas fim do livro. A API `spine_current` também acessa o índice diretamente, portanto a presença de itens deve ser validada antes de usá-la. A interface visual e o índice hierárquico continuam sem validação.

No mesmo experimento, a biblioteca recuperou três imagens e duas folhas de estilo de cada um dos dois livros, sem retorno vazio. Foram examinadas apenas essas amostras; isso não comprova que todos os recursos ou links sejam renderizados corretamente.

## Rastreabilidade inicial

Os cenários detalhados estão na especificação. Nenhuma verificação foi executada nesta fase.

| Requisitos | Verificação de aceitação planejada | Situação |
| --- | --- | --- |
| RF01, RF10, RF11 | Abrir edição real por Finder, Calibre e CLI; recuperar posição e verificar integridade do original. | TODO: definir corpus e escopo da versão. |
| RF02–RF04 | Exercitar combinações de composição e movimento, navegação e repaginação preservando o trecho. | TODO: resolver casos de fronteira e critérios de paginação. |
| RF05–RF06 | Alterar aparência e recuperar comandos por teclado em janela e tela cheia. | TODO: definir critérios mensuráveis de acessibilidade. |
| RF07 | Controlar narração e verificar ordem de leitura com VoiceOver. | TODO: decidir inclusão e motor. |
| RF08–RF09 | Traduzir intervalo, cancelar e retomar; verificar consentimento e disponibilidade offline da leitura. | TODO: decidir inclusão e provedores. |
| RF12–RF14 | Criar, listar e remover marcações; editar anotação Markdown; reabrir e repaginar preservando a associação ao trecho. | Regras definidas. Verificação pendente. |
| RF15–RF16 | Consultar significado e validar interoperabilidade com Calibre. | TODO: definir dicionário e operações e formatos de troca. |
| RF17 | Alterar atalho em Preferences, verificar persistência, conflitos e restauração. | TODO: definir tratamento de combinações reservadas pelo sistema. |
| RNF01–RNF03 | Verificar isolamento do núcleo, identidade visual e acessibilidade da interface aprovada. | TODO: definir contratos, métricas e ambientes. |

## Próxima etapa

Definir o escopo da primeira versão e resolver as ambiguidades que alteram seus critérios de aceite antes de congelar a especificação e avançar ao projeto arquitetural.
