import SwiftUI

struct RegistrationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var isShowingTerms = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Registrar o theReader").font(.title2)
            Text("Informe seu e-mail para registrar seu uso e receber informações sobre novas versões.")
            TextField("E-mail", text: $email)
            Text("O serviço de registro ainda não está configurado.")
                .foregroundStyle(.secondary)
            HStack {
                Button("Termos de uso e privacidade") { isShowingTerms = true }
                Spacer()
                Button("Fechar") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Registrar") { }
                    .disabled(true)
            }
        }
        .padding(24)
        .frame(width: 480)
        .sheet(isPresented: $isShowingTerms) { RegistrationTermsView() }
    }
}

private struct RegistrationTermsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Termos de uso e privacidade").font(.headline)
            Text("O registro solicita apenas seu endereço de e-mail. Ele será usado para identificar o cadastro, contabilizar endereços registrados e entrar em contato sobre novas versões do theReader.")
            Text("Um mesmo endereço pode ser usado em mais de uma instalação; por isso, a quantidade de e-mails registrados não corresponde necessariamente ao número de instalações.")
            Text("Para solicitar informações ou a exclusão do seu cadastro, entre em contato pelo endereço contato@intelliurb.com.")
            HStack {
                Spacer()
                Button("Fechar") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }
        .padding(24)
        .frame(width: 480)
    }
}
