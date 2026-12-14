# Registro de usuários

## Requisitos solicitados

- O menu do aplicativo oferece **Registrar…** e abre um formulário que solicita somente o endereço de e-mail.
- O formulário oferece acesso aos termos de uso e privacidade antes do envio.
- O e-mail será usado para identificar o cadastro, contar endereços registrados e informar o usuário sobre novas versões do theReader.
- Os registros devem ser encaminhados a `contato@intelliurb.com` por meio de comunicação criptografada.
- O endereço indicado para a página de registro é `https://intelliurb.com/theReader/registration.html`.

Coletar, transmitir e guardar um e-mail constitui tratamento de dados pessoais. A contagem de endereços distintos não determina quantas instalações existem: um endereço pode corresponder a mais de uma instalação.

## Pendências de implementação e verificação

- TODO: identificar a hospedagem, o acesso e os recursos de backend disponíveis em intelliurb.com.
- TODO: definir o contrato do serviço HTTPS, a entrega ao destinatário e o tratamento de erros, sem distribuir credenciais no aplicativo.
- TODO: confirmar a política de retenção, exclusão e proteção dos registros antes de afirmar esses detalhes aos usuários.
- TODO: implementar e validar o envio real, a confirmação de recebimento e a criptografia em trânsito. HTTPS entre aplicativo e servidor não garante, por si só, criptografia de ponta a ponta do e-mail.
- TODO: testar a abertura pelo menu, validação de endereço, termos de uso e privacidade e comunicação com o serviço implantado.

Até que o serviço esteja configurado, a interface informa sua indisponibilidade e o botão de envio permanece desativado.
