import SwiftUI

struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: DashboardViewModel?
    @State private var selectedAgent: Agent?

    var body: some View {
        Group {
            if let viewModel {
                dashboardContent(viewModel: viewModel)
            } else {
                LoadingView(message: "Loading agents...")
            }
        }
        .navigationTitle("Agents")
        .task {
            if viewModel == nil {
                let vm = DashboardViewModel(
                    apiClient: appState.apiClient,
                    appGroupStore: appState.appGroupStore
                )
                viewModel = vm
                await vm.loadAgents()
                vm.startAutoRefresh()
            }
        }
        .onDisappear {
            viewModel?.stopAutoRefresh()
        }
        .navigationDestination(item: $selectedAgent) { agent in
            AgentDetailView(agentId: agent.id)
        }
    }

    @ViewBuilder
    private func dashboardContent(viewModel: DashboardViewModel) -> some View {
        if let error = viewModel.error, viewModel.agents.isEmpty {
            ErrorView(message: error) {
                Task { await viewModel.loadAgents() }
            }
        } else if viewModel.agents.isEmpty && !viewModel.isLoading {
            EmptyStateView(
                systemImage: "cpu",
                title: "No Agents",
                subtitle: "Create a cloud agent in Cursor or tap the Create tab to get started."
            )
        } else {
            VStack(spacing: 0) {
                filterBar(viewModel: viewModel)
                agentList(viewModel: viewModel)
            }
        }
    }

    private func filterBar(viewModel: DashboardViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: viewModel.selectedFilter == nil) {
                    viewModel.selectedFilter = nil
                }
                ForEach(AgentStatus.allCases, id: \.self) { status in
                    FilterChip(title: status.displayName, isSelected: viewModel.selectedFilter == status) {
                        viewModel.selectedFilter = (viewModel.selectedFilter == status) ? nil : status
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func agentList(viewModel: DashboardViewModel) -> some View {
        List {
            ForEach(viewModel.filteredAgents) { agent in
                AgentRowView(agent: agent)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedAgent = agent
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            Task { await viewModel.deleteAgent(agent) }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .onAppear {
                        if agent.id == viewModel.filteredAgents.last?.id {
                            Task { await viewModel.loadMore() }
                        }
                    }
            }

            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadAgents()
        }
    }
}

// MARK: - Filter Chip

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.systemGray5), in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
    }
}
