import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: SettingsViewModel?
    @State private var showLogoutConfirmation = false

    var body: some View {
        Group {
            if let viewModel {
                settingsContent(viewModel: viewModel)
            } else {
                LoadingView(message: "Loading...")
            }
        }
        .navigationTitle("Settings")
        .task {
            if viewModel == nil {
                let vm = SettingsViewModel(
                    apiClient: appState.apiClient,
                    keychainService: appState.keychainService
                )
                viewModel = vm
                await vm.loadUserInfo()
            }
        }
    }

    private func settingsContent(viewModel: SettingsViewModel) -> some View {
        Form {
            Section("Account") {
                if let email = viewModel.userInfo?.userEmail {
                    LabeledContent("Email", value: email)
                }
                if let keyName = viewModel.userInfo?.apiKeyName {
                    LabeledContent("API Key Name", value: keyName)
                }
                LabeledContent("API Key", value: viewModel.maskedAPIKey)
            }

            Section("About") {
                LabeledContent("App", value: "CursorHub")
                LabeledContent("Version", value: "1.0.0")

                Link(destination: URL(string: "https://cursor.com/docs/cloud-agent/api/endpoints")!) {
                    Label("Cursor API Docs", systemImage: "book")
                }
                Link(destination: URL(string: "https://cursor.com/settings")!) {
                    Label("Cursor Dashboard", systemImage: "arrow.up.right.square")
                }
            }

            Section {
                Button(role: .destructive) {
                    showLogoutConfirmation = true
                } label: {
                    HStack {
                        Spacer()
                        Text("Sign Out")
                        Spacer()
                    }
                }
                .confirmationDialog(
                    "Sign out of CursorHub?",
                    isPresented: $showLogoutConfirmation
                ) {
                    Button("Sign Out", role: .destructive) {
                        appState.logout()
                    }
                } message: {
                    Text("Your API key will be removed from this device.")
                }
            }
        }
    }
}
