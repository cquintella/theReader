# Primeira versão — proposta para decisão

Estado: **proposta, não aprovada nem congelada**. Esta seleção organiza os requisitos da [especificação](especificacao.md) para revisão; não altera decisões já aprovadas.

## Objetivo

Abrir um livro local no macOS, lê-lo com controles de navegação e aparência, fechar o aplicativo e retomar a passagem posteriormente, sem conexão de rede.

## Ordem de desenvolvimento

1. Abrir e exibir EPUB e MOBI reais, preservando o arquivo original e identificando arquivos incompatíveis ou protegidos.
2. Implementar navegação, índice, modos de leitura, aparência e retomada da posição.
3. Implementar âncoras, marcadores, destaques e anotações persistentes.
4. Integrar a sincronização bidirecional com o Calibre e validar conflitos e recuperação.

As verificações acompanham cada etapa. A escolha das bibliotecas de leitura e o projeto da ligação entre Rust e SwiftUI ainda precisam ser definidos.

## Seleção recomendada

| Requisitos | Proposta | Aceitação a demonstrar com livros reais |
| --- | --- | --- |
| RF01, RF10, RF11 | Abrir EPUB de texto fluido e MOBI sem DRM pelo diálogo, Finder, Calibre e CLI. | Cada entrada abre o livro com aplicativo fechado e aberto; o arquivo original permanece intacto; erros de arquivo incompatível ou protegido são identificados. TODO: delimitar variantes e corpus. |
| RF02–RF04 | As quatro combinações de uma ou duas páginas e movimento paginado ou contínuo, com índice, saltos e repaginação. | Percorrer combinações; saltar nos limites; alterar janela e tipografia preservando passagem; fechar e reabrir no mesmo trecho. TODO: especificar casos de fronteira e representação da posição. |
| RF05–RF06 | Tipografia, cores, temas claro, escuro, sépia e console, janela, tela cheia e barra ocultável. | Aplicar fonte instalada, restaurar padrão e recuperar comandos por menus e teclado, inclusive com a barra oculta. |
| RF12–RF14 | Marcadores por âncora, destaques persistentes e anotações Markdown associadas a trechos; listar e navegar pelas marcações. | Criar cada marcação em um livro real, repaginar, fechar e reabrir; localizar o mesmo trecho, editar a anotação e remover marcações sem alterar o livro. |
| RF15–RF16 | Consultar o significado de uma palavra selecionada e sincronizar automaticamente marcações nos dois sentidos com o Calibre. | TODO: definir dicionário e idiomas; verificar interfaces do Calibre, fidelidade de âncoras e Markdown, conflitos e critérios para sincronização. |
| RF17 | Personalizar atalhos em Preferences e restaurar padrões. | Alterar um atalho, verificar a ação e sua persistência após reinício, detectar conflito e restaurar o padrão. |
| RNF01–RNF03 | Núcleo Rust independente, interface macOS nativa, leitura minimalista inspirada no Apple Books, identidade visual original e acessibilidade. `Command + Shift + M` abre e fecha o menu de leitura. | Verificar núcleo sem framework gráfico, controles nomeados, foco e operação por teclado e VoiceOver; validar protótipo visual e alternância do menu. TODO: verificar conflitos com atalhos configurados, metas e ambientes. |

## Proposta para versões posteriores

- RF07: narração integrada.
- RF08 e RF09: tradução e integração com OpenAI, Ollama e llama.cpp.
- Tauri e interface nativa Windows.

Esses itens continuam requisitos do produto. Sua exclusão da primeira versão é apenas uma proposta, para aprovação ou alteração por Carlos.

## Decisões necessárias antes do congelamento

1. Confirmar esta seleção ou definir outra, especialmente narração, tradução e IA.
2. Delimitar versões e variantes de EPUB e MOBI, direção de leitura e layout fixo. Selecionar livros reais, com origem, edição e checksum registrados, para aceitação.
3. Definir a contagem de páginas em cada modo. Identificação de edição e recuperação de âncoras seguem [Âncoras e marcações](ancoras-e-marcacoes.md).
4. Para qualquer geração de Apple Silicon e a versão mais recente do macOS, definir a política de atualização da versão suportada, critérios de acessibilidade e metas de desempenho.
5. Resolver lacunas de critérios e aprovar a especificação da versão. Toolkit, bibliotecas e contratos pertencem ao projeto posterior e exigem decisão específica.
6. Validar a recuperação de marcações e a lista por livro, com ordenação pela sequência de leitura, filtros e busca.
7. Decidir a origem e os idiomas do dicionário e se a consulta deve funcionar offline. Definir edição e visualização Markdown, incluindo recursos suportados e tratamento seguro de conteúdo incorporado.
8. Verificar suporte e limitações da sincronização bidirecional automática de marcadores, destaques e anotações com instalações e livros reais. Verificar conflitos, exclusões e falhas, além da fidelidade do Markdown e das âncoras. A posição de leitura fica local.

## Evidências

Nenhum cenário foi executado. Não existe implementação a homologar. O planejamento de sistema, integração e testes unitários será detalhado nas fases correspondentes do Modelo V, com rastreabilidade aos requisitos selecionados.
