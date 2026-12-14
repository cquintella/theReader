![theReader: livro aberto com marcador, sobre fundo em tons de papel e laranja](docs/images/thereader-banner.png)

# theReader

[Baixar o theReader para macOS (Apple Silicon)](https://github.com/cquintella/theReader/releases/latest) · [English](README.md)

[Manual de identidade visual](docs/identidade-visual.md)

Leitor de ebooks open source, leve e personalizável, com núcleo em Rust e primeira interface nativa para macOS.

O projeto está em desenvolvimento. A janela SwiftUI possui abertura inicial de EPUB e de MOBI, AZW3 e AZW4 convertidos pelo Calibre, com leitura por seções. Arquivos com DRM não são suportados. AZW4 é convertido para EPUB e pode perder a diagramação original; a leitura desse formato ainda precisa ser validada com livros reais. O escopo completo de navegação e a interface de leitura ainda estão em implementação.

- [Especificação de requisitos e Modelo V](docs/especificacao.md)
- [Análise e decisões pendentes](docs/analise.md)
- [Proposta de escopo da primeira versão](docs/escopo-primeira-versao.md)
- [Análise de âncoras e marcações](docs/ancoras-e-marcacoes.md)
- [Roadmap](docs/roadmap.md)

O desenvolvimento segue Waterfall com Modelo V, com requisitos rastreáveis e verificações vinculadas a cada fase. A leitura básica deverá funcionar offline. A especificação reúne as funcionalidades solicitadas, mas sua presença no documento não significa que já estejam incluídas na primeira versão.

O projeto é licenciado sob a [Mozilla Public License 2.0](LICENSE).

O aplicativo não foi aprovado pela Apple e não será submetido à aprovação da Apple. As versões distribuídas não são notarizadas, e o macOS pode apresentar avisos ao abri-las.

## Instalar uma versão publicada

Baixe o instalador (`.pkg`) para Apple Silicon na [página de releases](https://github.com/cquintella/theReader/releases). Também está disponível um `.zip` com o aplicativo.

### Verificar o download

No Terminal, calcule o hash SHA-256 do arquivo baixado. Para o instalador 0.3.1 na pasta Downloads:

```sh
shasum -a 256 ~/Downloads/TheReader-0.3.1-macOS-arm64.pkg
```

O hash do instalador 0.3.1 publicado deve ser:

```text
c64bacba2978deea080d940d12101002d5efe4bd20974bc573e3ebad2fef9022
```

Para o `.zip` 0.3.1, execute `shasum -a 256 ~/Downloads/TheReader-0.3.1-macOS-arm64.zip` e compare o resultado com:

```text
7432905c2627ba5432d3d507ce8c2872fd8ce093532fd3a53ccda72c088c5bc0
```

Se os hashes forem diferentes, não abra o arquivo; baixe-o novamente. Estes valores são exclusivos da versão 0.3.1. Para outras versões, use o arquivo de hashes da release correspondente; o [arquivo de hashes da 0.3.1](https://github.com/cquintella/theReader/releases/download/v0.3.1/SHA256SUMS-0.3.1.txt) lista os dois downloads. A igualdade confirma a correspondência com o hash publicado, mas não substitui uma assinatura digital autenticada nem a notarização da Apple.

### Abrir o instalador

O instalador não é assinado com um Apple Developer ID nem notarizado. Após verificar o download, abra o `.pkg` no Finder. Se o macOS bloqueá-lo, abra **Ajustes do Sistema → Privacidade e Segurança**, role até a seção de segurança e escolha **Abrir Mesmo Assim**. Confirme o aviso e conclua a instalação. Na primeira abertura, o aplicativo instalado pode exigir o mesmo procedimento. Para o `.zip`, descompacte-o e siga o mesmo processo ao abrir o aplicativo.

Essas etapas criam uma exceção para o software selecionado. Consulte as [instruções da Apple para abrir aplicativos com segurança](https://support.apple.com/pt-br/102445). A correspondência do hash não comprova que o software seja seguro.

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
open macos/.build/TheReader-0.3.1-macOS-arm64.pkg
```

O instalador não é assinado nem notarizado pela Apple.

### Usar o theReader com o Calibre

1. Instale o theReader em Aplicativos e mantenha o Calibre instalado para abrir livros MOBI, AZW3 e AZW4.
2. No Finder, selecione um arquivo EPUB e pressione `Command + I`. Em **Abrir com**, escolha theReader e clique em **Alterar Tudo**. Repita com MOBI, AZW3 e AZW4 conforme desejar.
3. Feche o Calibre e execute o script abaixo, informando o caminho da instalação. Ele desativa o visualizador interno para EPUB, MOBI, AZW3 e AZW4, mantendo os demais formatos. Alternativamente, faça isso em **Preferências → Interface → Comportamento** no Calibre.

   ```sh
   ./macos/configure-calibre.sh /Applications/calibre.app
   ```

   Use `./macos/configure-calibre.sh --help` para ver outras instruções. Para desfazer a mudança, marque os formatos desejados novamente nas preferências do Calibre.
4. Abra um livro pelo Calibre. Para escolher um formato específico de um livro, clique com o botão secundário em **Visualizar**.

O Calibre passa ao macOS a abertura dos formatos que não usam o leitor interno. Consulte o [manual do Calibre](https://manual.calibre-ebook.com/en/gui.html#view) e as [instruções da Apple para alterar o aplicativo padrão](https://support.apple.com/guide/mac-help/mh35597/mac).

Para abrir arquivos pelo ícone do Dock, execute o pacote `.app`. Ao iniciar com `swift run`, o aplicativo encaminha a execução para esse pacote se ele já tiver sido construído. Reconstrua o pacote após alterações no código. A conversão de MOBI, AZW3 e AZW4 usa o Calibre instalado em `/Applications/calibre.app`. O pacote é destinado ao desenvolvimento e ainda não está preparado para distribuição.

O alvo de produto é qualquer geração de Apple Silicon e a versão mais recente do macOS. O macOS 13 declarado no pacote é provisório e ainda não aplica essa política de suporte; os requisitos de hardware e sistema ainda precisam ser verificados na distribuição.
