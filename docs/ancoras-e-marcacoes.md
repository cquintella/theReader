# Âncoras e marcações

Decisões de projeto para RF04, RF12–RF14 e RF16. O escopo da versão e a homologação da integração seguem o Modelo V.

## Identidade e localização

- O identificador de edição é o formato mais o SHA-256 do arquivo original. O caminho é apenas uma referência para reabrir o arquivo. Ao abrir uma cópia idêntica, mesmo em outro caminho, recuperar as mesmas marcações. Título, ISBN e ID da biblioteca Calibre podem sugerir pareamento, mas não comprovam identidade.
- Se o hash mudar, tratar o arquivo como outra revisão. Oferecer transferência explícita das marcações, preservando os originais. Usar a citação e seu contexto para apresentar candidatos. Mesmo uma correspondência única exige confirmação para migrar entre revisões. Sem correspondência ou com ambiguidade, manter a marcação visível como não localizada, com opção de selecionar o trecho manualmente.
- Usar uma seção na ordem de leitura e um localizador estrutural como base. Para EPUB, adotar [EPUB CFI](https://idpf.org/epub/linking/cfi/epub-cfi.html), respeitando suas unidades UTF-16 nos deslocamentos. Para MOBI, usar um localizador próprio da representação de leitura, com versão explícita. Guardar uma citação textual e contexto anterior e posterior quando houver texto. Na mesma edição, validar o localizador contra o contexto e, se necessário, buscar uma correspondência textual única com contexto compatível. Caso contrário, sinalizar âncora não resolvida.
- Marcadores guardam um ponto ou a seleção que os originou. Destaques e notas associados a texto usam intervalos. Uma seleção entre seções é representada por intervalos em ordem de leitura, um por seção. Para conteúdo sem texto, permitir marcador e nota associados a um elemento identificável. O destaque visual se aplica ao texto selecionado.
- A posição de leitura usa o mesmo modelo de localização. Ao repaginar, manter o início da mesma passagem visível. Os números de página são calculados para o layout atual.

## Persistência e lista

Guardar posição e marcações localmente, fora do ebook, em armazenamento transacional com esquema versionado. Usar SQLite para salvar alterações de conteúdo e seus estados de sincronização na mesma transação. Cada marcação tem um identificador estável. Preservar a fonte Markdown digitada e permitir acesso à nota mesmo quando seu trecho estiver indisponível. A escolha da biblioteca Rust para acesso ao SQLite fica para o projeto detalhado.

Organizar a lista por livro e ordem de leitura, com filtros por tipo e busca no texto disponível da marcação. Exibir o trecho e seu estado para que uma âncora não resolvida possa ser corrigida. Abrir, editar e excluir marcações pela mesma lista.

## Calibre

Adotar o JSON de `calibredb annotations` como interface candidata à integração. O Calibre 9.20 é a versão de referência para a primeira validação local. Confirmar a versão e a disponibilidade do comando antes de sincronizar. Parear explicitamente uma edição local com biblioteca, livro, formato e perfil do Calibre. Validar a correspondência exata dos arquivos antes de trocar âncoras. Usar as operações da CLI, preservando os arquivos dos livros e o banco interno do Calibre. [Manual do calibredb](https://manual.calibre-ebook.com/generated/en/calibredb.html#annotations)

Após ativação por biblioteca, sincronizar ao abrir um livro pareado e em segundo plano quando houver alterações ou quando o Calibre voltar a ficar disponível. Comparar ambos os lados com o último estado confirmado. Propagar alterações unilaterais e fundir alterações idênticas. Quando ambos os lados tiverem alterações diferentes, preservar as duas versões e pedir ao leitor que resolva o conflito. Aplicar a mesma regra a exclusão concorrente com edição. Uma ausência em exportação incompleta não comprova exclusão.

Reutilizar UUIDs de destaques e manter um vínculo persistente para itens do Calibre. Como o Calibre mescla marcadores por título, bloquear a escrita quando houver colisão ambígua. Confirmar cada operação com nova leitura antes de registrar convergência. Manter exclusões pendentes até confirmação e repetir operações interrompidas sem duplicar itens. Preservar sempre o Markdown local. Se a conversão para nota do Calibre perder conteúdo ou a âncora não puder ser convertida, sinalizar o item e manter a versão original disponível. A posição de leitura permanece local na primeira versão.

## Verificações planejadas

- Usar livros reais com procedência, edição e checksum registrados. Verificar repaginação, reabertura após renomear ou mover o arquivo, lista e navegação, edição e remoção de marcações. Conferir o checksum do original.
- Usar revisões reais para verificar recuperação de trechos repetidos, âncoras não resolvidas e migração com confirmação. Verificar seleções entre seções e marcações em elementos não textuais.
- Em biblioteca isolada do Calibre 9.20, criar marcações reais nos dois aplicativos e verificar ida e volta, fidelidade das âncoras e do Markdown, conflitos, exclusões, colisões de título e retomada após interrupção.
- TODO: comprovar o mapeamento de âncoras, inclusive MOBI, e a fidelidade das notas antes de declarar compatibilidade por formato. Até a comprovação, manter itens incompatíveis disponíveis localmente e sinalizar a limitação.

A implementação e os cenários de aceitação permanecem pendentes.

## Verificação local inicial

Com Calibre 9.20, uma tentativa de listar a biblioteca original falhou porque o Calibre tentou criar nela um arquivo de verificação e o ambiente recusou a escrita. Em uma biblioteca temporária isolada, foi adicionada uma cópia de um EPUB real, *The Chicago Manual of Style*. O comando de adição registrou o livro, mas um plugin de metadados exibiu erro de permissão ao tentar gravar preferências. A listagem posterior confirmou o EPUB na biblioteca temporária. A exportação JSON de anotações, executada isoladamente, retornou uma coleção versão 1 vazia. Uma tentativa simultânea com outro comando falhou por bloqueio da biblioteca; a repetição sequencial funcionou.

Essa verificação confirma apenas a criação da biblioteca de teste e a exportação de uma coleção vazia. TODO: obter marcações reais e verificar importação, conversão de âncoras, conflitos e exclusões. Os testes completos de sincronização permanecem pendentes.
