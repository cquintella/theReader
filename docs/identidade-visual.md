# Manual de identidade visual do theReader

Este manual registra a identidade visual existente do theReader e orienta sua aplicação no aplicativo, na documentação e em materiais digitais. Recomendações para novas peças são identificadas como **orientação**; elas não representam recursos já implementados nem uma decisão definitiva de marca.

## 1. Identidade

O theReader é um leitor de livros digitais para quem precisa ler e estudar sem interrupções desnecessárias. Sua apresentação combina a familiaridade do livro físico com uma interface nativa de leitura para macOS.

A identidade deve transmitir:

- **Foco:** o conteúdo do livro é o elemento principal.
- **Sobriedade:** poucos elementos visuais e hierarquia clara.
- **Conforto:** cores e tipografia adequadas a períodos prolongados de leitura.
- **Familiaridade:** referências ao livro aberto, ao papel e ao marcador de página.
- **Precisão:** controles compreensíveis, acessíveis e consistentes com o macOS.

O estilo da interface segue a proposta minimalista de leitura aprovada para o aplicativo, com referências ao Apple Books, preservando a identidade própria do theReader.

## 2. Nome e monograma

O nome é escrito **theReader**: `t` minúsculo, `R` maiúsculo e as demais letras minúsculas. O nome não recebe espaço entre as palavras.

O monograma é **tR**, também com `t` minúsculo e `R` maiúsculo. Ele identifica o aplicativo em contextos compactos, como o ícone e a abertura.

Use o nome completo quando for importante identificar o produto para alguém que ainda não o conhece. Use o monograma quando o contexto já deixar claro que se trata do theReader.

## 3. Assinaturas visuais

### Ícone do aplicativo

O ícone atual apresenta um livro aberto, páginas claras, capa e marcador em vermelho profundo, com o monograma `tR` em tipografia serifada na página direita.

Arquivos existentes:

- [Ícone PNG](../macos/Resources/AppIcon.png): imagem com transparência, apropriada para peças digitais.
- [Ícone ICNS](../macos/Resources/AppIcon.icns): recurso do pacote macOS.

**Orientação:** preserve a proporção original, a legibilidade do monograma e o contraste com o fundo. Ao reduzir o ícone, confira o resultado no tamanho final. Evite cortar o livro ou alterar isoladamente a cor, o formato ou a posição de seus elementos.

### Abertura

A splash implementada usa o monograma `tR` em **Times New Roman**, tamanho **180 pontos**, na cor semântica `.orange` do SwiftUI. Durante a abertura, a janela fica transparente e seus controles são ocultados; depois, a aparência normal é restaurada.

A cor `.orange` é definida pelo sistema. Não há um valor hexadecimal fixo de laranja estabelecido para a marca. O tamanho de 180 pontos descreve a implementação da splash e não deve ser tratado como tamanho universal para outras mídias.

### Banner

O [banner do README](images/thereader-banner.png) combina o livro aberto e o marcador vermelho com fundo claro em tons de papel, detalhes alaranjados e o nome `theReader` em serifas. O arquivo atual tem **2172 × 724 pixels**.

**Orientação:** use o banner completo em superfícies horizontais. Preserve a proporção, não corte o nome ou o ícone e mantenha espaço ao redor da imagem. Para formatos muito diferentes, crie uma composição própria em vez de deformar o arquivo.

### Área de proteção

**Orientação inicial:** deixe ao redor de cada assinatura um espaço livre equivalente, no mínimo, à altura da letra `t` do monograma utilizado na peça. A medida é uma referência de composição, não uma especificação já validada para todos os formatos. Não coloque texto ou controles sobre o ícone ou o nome.

## 4. Cores

A linguagem visual combina papel claro, texto escuro, vermelho profundo do livro e do marcador, e laranja na splash e no banner. O ícone e o banner são imagens com variações de cor e textura; não existe ainda uma paleta de marca com valores sólidos homologados para esses elementos.

Os temas de leitura abaixo correspondem a valores efetivamente definidos no aplicativo:

| Tema | Fundo | Texto | Uso |
| --- | --- | --- | --- |
| Claro | `#FFFFFF` | `#171717` | Leitura em fundo branco. |
| Escuro | `#181818` | `#EEEEEE` | Leitura em fundo escuro. |
| Sépia | `#F4ECD8` | `#403528` | Leitura em tons quentes de papel. |
| Console | `#000000` | `#53E06D` | Leitura com texto verde sobre preto. |

A cor da janela acompanha o fundo do tema de leitura. Os controles nativos e materiais translúcidos devem manter legibilidade conforme a aparência do sistema.

**Orientação:** reserve vermelho e laranja para identidade e pontos de ênfase; não os use em excesso no texto de leitura. Não dependa somente de cor para comunicar estado, ação ou erro. Verifique o contraste de cada nova combinação, inclusive nos modos claro e escuro.

## 5. Tipografia

A identidade combina serifas associadas à leitura com a tipografia nativa do macOS para controles e informações da interface.

- **Splash:** Times New Roman, conforme a implementação atual.
- **Tela inicial:** fonte serifada do sistema para o nome `theReader`; controles usam estilos do sistema.
- **Interface:** estilos semânticos do SwiftUI para títulos, corpo, legendas e controles.
- **Conteúdo dos livros:** deve permanecer legível e respeitar as opções de tamanho de fonte do leitor e, quando aplicável, a formatação da publicação.

**Orientação:** não substitua a tipografia nativa dos controles por uma fonte decorativa. Preserve a distinção entre título, informação secundária e ação. Em novas peças institucionais, prefira uma serifa de desenho sóbrio compatível com o nome e uma sans-serif legível para informações auxiliares. Nenhuma família adicional está definida como fonte oficial.

## 6. Interface e componentes

### Área de leitura

A página do livro ocupa a maior parte da janela. A barra de leitura aparece ao aproximar o ponteiro da parte superior e pode ser fixada pelo usuário. O título do livro aparece abaixo dos controles. O indicador de página aparece próximo ao centro do rodapé durante a interação.

A interface deve evitar elementos permanentes que concorram com o conteúdo. Não oculte, porém, ações ou informações essenciais sem oferecer um meio claro de recuperá-las.

### Barra de leitura

A barra existente reúne índice, acesso à capa, navegação, tamanho de texto, tema, preferências e fixação. Ela usa material translúcido do sistema e cantos arredondados. A navegação mantém os comandos de retrocesso à esquerda e os de avanço à direita.

Ícones precisam de nome acessível e descrição de ajuda. Seus significados não devem depender exclusivamente de aparência ou posição. Use controles nativos e símbolos reconhecíveis quando apropriado.

### Painel lateral

O painel de leitura apresenta índice, marcadores, destaques e anotações em abas. A exclusão de itens ocorre por seleção e confirmação. Preserve a hierarquia visual entre as abas, a lista, a ação de excluir e o comando de fechar.

### Formulários e diálogos

**Orientação:** use rótulos claros, poucas informações por tela e ações com nomes explícitos. Informe estados de carregamento, sucesso e erro de forma compreensível. Para ações destrutivas, identifique os itens afetados e solicite confirmação quando não houver desfazer.

## 7. Acessibilidade e internacionalização

- Mantenha textos alternativos para imagens informativas, incluindo o banner.
- Forneça rótulos acessíveis e ajuda para botões representados somente por ícones.
- Garanta navegação por teclado e foco visível.
- Considere textos mais longos, aumento de fonte e tamanhos de janela variados.
- Não transmita informações somente por cor ou por um efeito visual discreto.
- Verifique legibilidade, contraste e foco nos quatro temas de leitura.
- Mantenha português do Brasil e inglês na interface e nos materiais destinados aos dois públicos; textos traduzidos não devem ser incorporados à imagem quando precisarem ser acessíveis ou localizáveis.

## 8. Aplicação em peças digitais

Para README, página de produto, documentação e materiais de divulgação:

1. Apresente o nome como `theReader` e use os arquivos de identidade existentes.
2. Dê prioridade ao conteúdo e mantenha margens e espaçamento confortáveis.
3. Use fundos claros ou escuros que preservem contraste e a integridade visual do ícone.
4. Mantenha coerência entre o conteúdo da peça e o estado real do produto.
5. Descreva corretamente os formatos, a disponibilidade e as limitações; a identidade visual não deve sugerir aprovação ou notarização pela Apple.

## 9. Itens a definir

- TODO: homologar cores sólidas de marca e seus usos, incluindo valores para vermelho e laranja fora das cores semânticas do sistema.
- TODO: definir versões vetoriais oficiais do nome e do monograma, se necessárias.
- TODO: validar área de proteção, dimensões mínimas e uso sobre fundos variados.
- TODO: verificar contraste e legibilidade dos componentes reais nos quatro temas e com recursos de acessibilidade do macOS.
- TODO: definir orientações de identidade para impressão, caso esse uso seja necessário.
