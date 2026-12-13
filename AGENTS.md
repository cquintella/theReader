# TheReader — instruções do projeto

Siga as preferências globais de Carlos e a [especificação](docs/especificacao.md). A primeira versão e sua arquitetura ainda não estão aprovadas: não trate propostas como decisões. Preserve a rastreabilidade dos requisitos e o processo Waterfall com Modelo V.

## Rust

- Prefira Rust seguro e idiomático. Represente invariantes com tipos, `enum` e visibilidade restrita; mantenha ownership, borrowing e ciclos de vida explícitos e simples.
- Mantenha o núcleo independente de frameworks gráficos e plataformas. Organize módulos por responsabilidade de domínio; introduza abstrações e dependências quando houver necessidade concreta.
- Use `Result` e erros com contexto para falhas recuperáveis; evite `unwrap`, `expect` e `panic!` em caminhos que recebem dados externos. Não oculte erros com fallback silencioso.
- Trate livros, metadados, arquivos e respostas de serviços como entradas não confiáveis. Valide limites de tamanho, profundidade e alocação conforme os formatos e requisitos aprovados; preserve o arquivo original.
- Evite cópias, alocações e sincronização desnecessárias sem sacrificar clareza. Meça antes de otimizar e registre condições e resultados reais.
- Restrinja `unsafe` ao mínimo necessário; documente em `// SAFETY:` as invariantes de cada bloco, exponha interfaces seguras e verifique os limites de FFI e ciclo de vida. Não introduza `unsafe` sem justificativa.
- Documente contratos públicos e comportamento não evidente; mantenha nomes, comentários e código em inglês. Não acrescente bibliotecas, toolchain ou arquitetura sem a aprovação exigida pelas instruções globais.
- Para mudanças de código, execute as verificações pertinentes no workspace real, incluindo `cargo fmt --check`, testes afetados e `cargo clippy -- -D warnings` quando disponíveis. Registre falhas e verificações não executadas; não use mocks nem invente fixtures ou resultados.
