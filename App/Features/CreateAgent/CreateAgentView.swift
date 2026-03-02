import SwiftUI

struct CreateAgentView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: CreateAgentViewModel?
    @State private var navigateToAgent: Agent?

    var body: some View {
        Group {
            if let viewModel {
                formContent(viewModel: viewModel)
            } else {
                LoadingView(message: "Loading...")
            }
        }
        .navigationTitle("Create Agent")
        .task {
            if viewModel == nil {
                let vm = CreateAgentViewModel(apiClient: appState.apiClient)
                viewModel = vm
                await vm.loadInitialData()
            }
        }
        .navigationDestination(item: $navigateToAgent) { agent in
            AgentDetailView(agentId: agent.id)
        }
        .onChange(of: viewModel?.createdAgent) { _, newAgent in
            if let agent = newAgent {
                navigateToAgent = agent
            }
        }
    }

    private func formContent(viewModel: CreateAgentViewModel) -> some View {
        Form {
            // Repository
            Section("Repository") {
                if viewModel.isLoadingRepos {
                    HStack {
                        ProgressView()
                        Text("Loading repositories...")
                            .foregroundStyle(.secondary)
                    }
                } else if viewModel.repositories.isEmpty {
                    Text("No repositories available. Check your API key permissions.")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                } else {
                    Picker("Repository", selection: Bindable(viewModel).selectedRepository) {
                        Text("Select a repository").tag(nil as CursorRepository?)
                        ForEach(viewModel.repositories) { repo in
                            Text(repo.displayName).tag(repo as CursorRepository?)
                        }
                    }
                }
            }

            // Prompt
            Section("Task Description") {
                TextEditor(text: Bindable(viewModel).promptText)
                    .frame(minHeight: 120)
                    .overlay(alignment: .topLeading) {
                        if viewModel.promptText.isEmpty {
                            Text("Describe what the agent should do...")
                                .foregroundStyle(.tertiary)
                                .padding(.top, 8)
                                .padding(.leading, 4)
                                .allowsHitTesting(false)
                        }
                    }
            }

            // Model
            Section("Model") {
                if viewModel.models.isEmpty && !viewModel.isLoadingModels {
                    Text("Using default model")
                        .foregroundStyle(.secondary)
                } else {
                    Picker("Model", selection: Bindable(viewModel).selectedModel) {
                        Text("Default").tag(nil as String?)
                        ForEach(viewModel.models, id: \.self) { model in
                            Text(model).tag(model as String?)
                        }
                    }
                }
            }

            // Target Options
            Section("Options") {
                TextField("Branch name (optional)", text: Bindable(viewModel).branchName)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Toggle("Auto-create Pull Request", isOn: Bindable(viewModel).autoCreatePR)
            }

            // Error
            if let error = viewModel.error {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.callout)
                }
            }

            // Create Button
            Section {
                Button {
                    Task { await viewModel.createAgent() }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isCreating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Label("Launch Agent", systemImage: "play.fill")
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
                .disabled(!viewModel.canCreate || viewModel.isCreating)
            }
        }
    }
}
