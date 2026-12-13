# TheReader

Leitor de ebooks open source, leve e personalizável, com núcleo em Rust e primeira interface nativa para macOS.

O projeto está em desenvolvimento. A janela SwiftUI possui uma implementação inicial de abertura de EPUB e de MOBI convertido pelo Calibre, com leitura por seções. O escopo completo de navegação e a interface de leitura ainda estão em implementação.

- [Especificação de requisitos e Modelo V](docs/especificacao.md)
- [Análise e decisões pendentes](docs/analise.md)
- [Proposta de escopo da primeira versão](docs/escopo-primeira-versao.md)
- [Análise de âncoras e marcações](docs/ancoras-e-marcacoes.md)

O desenvolvimento segue Waterfall com Modelo V, com requisitos rastreáveis e verificações vinculadas a cada fase. A leitura básica deverá funcionar offline. A especificação reúne as funcionalidades solicitadas, mas sua presença no documento não significa que já estejam incluídas na primeira versão.

O projeto é licenciado sob a [Mozilla Public License 2.0](LICENSE).

O aplicativo não foi aprovado pela Apple e não será submetido à aprovação da Apple. As versões distribuídas não são notarizadas, e o macOS pode apresentar avisos ao abri-las.

Para compilar e executar a janela inicial com Xcode e Swift instalados:

```sh
cargo build --manifest-path core/Cargo.toml
cd macos
swift run TheReader
```

Para criar o pacote de desenvolvimento reconhecido pelo Finder e pelo Dock:

```sh
./macos/build-app.sh
open macos/.build/TheReader.app
```

Para gerar um instalador macOS que instala o aplicativo em `/Applications`:

```sh
./macos/build-installer.sh
open macos/.build/TheReader-0.2.0-macOS-arm64.pkg
```

O instalador não é assinado nem notarizado pela Apple.

Para abrir arquivos pelo ícone do Dock, execute o pacote `.app`. Ao iniciar com `swift run`, o aplicativo encaminha a execução para esse pacote se ele já tiver sido construído. Reconstrua o pacote após alterações no código. O suporte inicial a MOBI usa o Calibre instalado em `/Applications/calibre.app`. O pacote é destinado ao desenvolvimento e ainda não está preparado para distribuição.

O alvo de produto é qualquer geração de Apple Silicon e a versão mais recente do macOS. O macOS 13 declarado no pacote é provisório e ainda não aplica essa política de suporte; os requisitos de hardware e sistema ainda precisam ser verificados na distribuição.
