![theReader: livro aberto com marcador, sobre fundo em tons de papel e laranja](docs/images/thereader-banner.png)

# theReader

[English](README.md) · [Baixar para macOS](https://github.com/cquintella/theReader/releases/latest) · [Site](https://www.intelliurb.com/theReader)

O theReader é um leitor de ebooks open source, com núcleo em Rust e interface nativa para macOS. A versão atual abre EPUB e usa o Calibre para converter MOBI, AZW3 e AZW4. Ela oferece temas de leitura, marcadores, destaques, anotações e atalhos de teclado. Livros com DRM não são suportados; a conversão de AZW4 pode alterar a diagramação e ainda precisa ser validada com livros reais.

## Baixar e instalar no macOS

A release publicada é para **Apple Silicon**. O aplicativo e o instalador não são assinados com Apple Developer ID nem notarizados. O aplicativo não foi aprovado pela Apple e não será submetido à aprovação da Apple.

1. Abra a [release mais recente](https://github.com/cquintella/theReader/releases/latest) e baixe o instalador `.pkg`. Também estão disponíveis um `.zip` com o aplicativo e um arquivo de hashes.
2. Verifique o arquivo conforme as instruções abaixo, antes de abri-lo.
3. Abra o `.pkg` no Finder. Se o macOS bloqueá-lo, abra **Ajustes do Sistema → Privacidade e Segurança**, role até a seção de segurança e clique em **Abrir Mesmo Assim**. Confirme o aviso e conclua a instalação.
4. Abra o theReader em Aplicativos. Se o macOS bloquear a primeira abertura do aplicativo, repita o procedimento em **Privacidade e Segurança → Abrir Mesmo Assim** para ele.

Para o `.zip`, descompacte-o primeiro e siga o mesmo procedimento ao abrir o aplicativo. Essas etapas criam uma exceção para o software escolhido; não é necessário desativar o Gatekeeper para todo o sistema. Consulte as [instruções da Apple](https://support.apple.com/pt-br/102445).

### Verificar o download

No Terminal, calcule o hash SHA-256 do arquivo baixado. Para o instalador **0.3.2** na pasta Downloads:

```sh
shasum -a 256 ~/Downloads/TheReader-0.3.2-macOS-arm64.pkg
```

O resultado deve ser:

```text
a53d6ab55fd843adfb57d6e917b94ab68d56003f9340723bb8940acfea2ca7ac
```

Para o `.zip` 0.3.2, execute `shasum -a 256 ~/Downloads/TheReader-0.3.2-macOS-arm64.zip`. O hash esperado é:

```text
82afaab41aa8843def83c27ffafa6d11f2a78bce57d0999429d7a63c92f5c47e
```

Se os hashes forem diferentes, não abra o arquivo. Baixe-o novamente. Estes valores são exclusivos da versão 0.3.2; para outras versões, use o arquivo de hashes da release correspondente. A igualdade confirma a correspondência com o valor publicado, mas não comprova a autenticidade nem substitui assinatura digital ou notarização da Apple.

## Usar o theReader

Abra um livro por **Arquivo → Abrir livro**, `Command + O`, ou arrastando um EPUB, MOBI, AZW3 ou AZW4 para a janela ou para o ícone no Dock. Para MOBI, AZW3 e AZW4, é necessário ter o Calibre instalado em `/Applications/calibre.app`. O menu **Ajuda** contém o manual em português e inglês.

Para usar o theReader no lugar do leitor interno do Calibre:

1. No Finder, selecione um arquivo do formato desejado, pressione `Command + I`, escolha theReader em **Abrir com** e clique em **Alterar Tudo**. Repita para cada formato.
2. Feche o Calibre e execute `./macos/configure-calibre.sh /Applications/calibre.app` no diretório do projeto. O script desativa o visualizador interno do Calibre para EPUB, MOBI, AZW3 e AZW4. Como alternativa, altere os formatos em **Preferências → Interface → Comportamento** do Calibre.
3. Abra um livro pelo Calibre. Use `./macos/configure-calibre.sh --help` para ver detalhes e como desfazer a mudança.

O Calibre passa esses formatos ao aplicativo padrão do macOS. Consulte o [manual do Calibre](https://manual.calibre-ebook.com/en/gui.html#view) e as [instruções da Apple para trocar o aplicativo padrão](https://support.apple.com/guide/mac-help/mh35597/mac).

## Projeto

O aplicativo está em desenvolvimento. Uma interface desktop para Windows está sendo estudada separadamente e não faz parte da release macOS publicada. Uma versão Pro com integração avançada de IA está planejada; o registro para testes beta ainda não está disponível.

O projeto usa a [Mozilla Public License 2.0](LICENSE). Consulte a [especificação](docs/especificacao.md), o [roadmap](docs/roadmap.md) e o [manual de identidade visual](docs/identidade-visual.md).

Para compilar o aplicativo macOS a partir do código-fonte, com Rust, Xcode e Swift instalados:

```sh
./macos/build-app.sh
open macos/.build/TheReader.app
```

Para gerar o instalador local, execute `./macos/build-installer.sh`. O aplicativo e o instalador de desenvolvimento não são notarizados.
