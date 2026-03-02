import SwiftUI

struct AgentDetailView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: AgentDetailViewModel?
    @State private var showDeleteConfirmation = false
    @State private var liveActivityError: String?

    let agentId: String

    var body: some View {
        Group {
            if let viewModel {
                detailContent(viewModel: viewModel)
            } else {
                LoadingView(message: "Loading agent...")
            }
        }
        .navigationTitle("Agent")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if viewModel == nil {
                let vm = AgentDetailViewModel(apiClient: appState.apiClient, agentId: agentId)
                viewModel = vm
                await vm.load()
                vm.startAutoRefresh()
            }
        }
        .onDisappear {
            viewModel?.stopAutoRefresh()
        }
    }

    @ViewBuilder
    private func detailContent(viewModel: AgentDetailViewModel) -> some View {
        if viewModel.isLoading && viewModel.agent == nil {
            LoadingView(message: "Loading agent...")
        } else if let error = viewModel.error, viewModel.agent == nil {
            ErrorView(message: error) {
                Task { await viewModel.load() }
            }
        } else if let agent = viewModel.agent {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        agentHeader(agent: agent, viewModel: viewModel)
                        actionButtons(agent: agent, viewModel: viewModel)
                        conversationSection(viewModel: viewModel)
                    }
                    .padding()
                }

                if agent.status.isActive {
                    followupBar(viewModel: viewModel)
                }
            }
        }
    }

    private func agentHeader(agent: Agent, viewModel: AgentDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(agent.name)
                    .font(.title2.bold())
                Spacer()
                AgentStatusBadge(status: agent.status)
            }

            VStack(alignment: .leading, spacing: 6) {
                Label(agent.repositoryName, systemImage: "folder")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let branch = agent.target?.branchName {
                    Label(branch, systemImage: "arrow.triangle.branch")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let ref = agent.source?.ref {
                    Label("Base: \(ref)", systemImage: "tag")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let date = agent.createdDate {
                    Label(date, format: .dateTime, systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            if let summary = agent.summary {
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func actionButtons(agent: Agent, viewModel: AgentDetailViewModel) -> some View {
        VStack(spacing: 8) {
            // Live Activity button
            if agent.status.isActive {
                let isTracking = appState.liveActivityManager.isTracking(agent.id)
                Button {
                    if isTracking {
                        Task {
                            await appState.liveActivityManager.stopTracking(
                                agentId: agent.id,
                                finalStatus: agent.status
                            )
                            await appState.pollingService.stopPolling(agentId: agent.id)
                        }
                    } else {
                        do {
                            try appState.liveActivityManager.startTracking(agent: agent)
                            Task {
                                await appState.pollingService.startPolling(agentId: agent.id)
                            }
                            liveActivityError = nil
                        } catch {
                            liveActivityError = error.localizedDescription
                        }
                    }
                } label: {
                    Label(
                        isTracking ? "Stop Monitoring" : "Monitor on Lock Screen",
                        systemImage: isTracking ? "bell.slash" : "bell.badge"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(isTracking ? .gray : .indigo)
            }

            if let error = liveActivityError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            // Other action buttons
            HStack(spacing: 12) {
                if agent.status.isActive {
                    Button {
                        Task { await viewModel.stopAgent() }
                    } label: {
                        Label(
                            viewModel.isStoppingAgent ? "Stopping..." : "Stop",
                            systemImage: "stop.circle"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                    .disabled(viewModel.isStoppingAgent)
                }

                if let url = agent.target?.url, let agentURL = URL(string: url) {
                    Link(destination: agentURL) {
                        Label("Open in Cursor", systemImage: "arrow.up.right.square")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .confirmationDialog("Delete this agent?", isPresented: $showDeleteConfirmation) {
                    Button("Delete", role: .destructive) {
                        Task {
                            await viewModel.load()
                        }
                    }
                }
            }
        }
    }

    private func conversationSection(viewModel: AgentDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Conversation")
                .font(.headline)

            if viewModel.messages.isEmpty {
                Text("No conversation messages yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.messages) { message in
                    ConversationBubbleView(message: message)
                }
            }
        }
    }

    private func followupBar(viewModel: AgentDetailViewModel) -> some View {
        HStack(spacing: 8) {
            TextField("Send follow-up...", text: Bindable(viewModel).followupText, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(1...4)

            Button {
                Task { await viewModel.sendFollowup() }
            } label: {
                if viewModel.isSendingFollowup {
                    ProgressView()
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                }
            }
            .disabled(viewModel.followupText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isSendingFollowup)
        }
        .padding()
        .background(.bar)
    }

    // Helper for Label with Date
    private func Label(_ date: Date, format: Date.FormatStyle.Type, systemImage: String) -> some View {
        SwiftUI.Label {
            Text(date, style: .relative) + Text(" ago")
        } icon: {
            Image(systemName: systemImage)
        }
    }
}
