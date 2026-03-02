import SwiftUI

struct UsageView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: UsageViewModel?

    var body: some View {
        Group {
            if let viewModel {
                usageContent(viewModel: viewModel)
            } else {
                LoadingView(message: "Loading usage data...")
            }
        }
        .navigationTitle("Usage")
        .task {
            if viewModel == nil {
                let vm = UsageViewModel(
                    apiClient: appState.apiClient,
                    appGroupStore: appState.appGroupStore
                )
                viewModel = vm
                await vm.load()
            }
        }
    }

    @ViewBuilder
    private func usageContent(viewModel: UsageViewModel) -> some View {
        if viewModel.isLoading && viewModel.userInfo == nil {
            LoadingView(message: "Loading usage data...")
        } else if let error = viewModel.error, viewModel.userInfo == nil {
            ErrorView(message: error) {
                Task { await viewModel.load() }
            }
        } else {
            ScrollView {
                VStack(spacing: 20) {
                    accountSection(viewModel: viewModel)
                    agentStatsSection(viewModel: viewModel)
                    statusBreakdownSection(viewModel: viewModel)
                    billingLinkSection()
                }
                .padding()
            }
            .refreshable {
                await viewModel.load()
            }
        }
    }

    private func accountSection(viewModel: UsageViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account")
                .font(.headline)

            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    if let email = viewModel.userInfo?.userEmail {
                        Label(email, systemImage: "envelope")
                            .font(.subheadline)
                    }
                    if let keyName = viewModel.userInfo?.apiKeyName {
                        Label(keyName, systemImage: "key")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func agentStatsSection(viewModel: UsageViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Agent Overview")
                .font(.headline)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 12) {
                StatCard(title: "Total", value: "\(viewModel.totalAgents)", color: .primary)
                StatCard(title: "Active", value: "\(viewModel.activeAgents)", color: .green)
                StatCard(title: "Completed", value: "\(viewModel.finishedAgents)", color: .blue)
                StatCard(title: "Failed", value: "\(viewModel.failedAgents)", color: .red)
            }
        }
    }

    private func statusBreakdownSection(viewModel: UsageViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Status Breakdown")
                .font(.headline)

            GroupBox {
                VStack(spacing: 0) {
                    statusRow("Creating", count: viewModel.creatingAgents, color: .orange)
                    Divider()
                    statusRow("Running", count: viewModel.runningAgents, color: .green)
                    Divider()
                    statusRow("Finished", count: viewModel.finishedAgents, color: .blue)
                    Divider()
                    statusRow("Failed", count: viewModel.failedAgents, color: .red)
                }
            }
        }
    }

    private func statusRow(_ name: String, count: Int, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(name)
                .font(.subheadline)
            Spacer()
            Text("\(count)")
                .font(.subheadline.monospacedDigit().bold())
        }
        .padding(.vertical, 8)
    }

    private func billingLinkSection() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Billing")
                .font(.headline)

            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    Text("For detailed cost breakdowns and billing management, visit the Cursor dashboard.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Link(destination: URL(string: "https://cursor.com/settings")!) {
                        Label("Open Cursor Dashboard", systemImage: "arrow.up.right.square")
                            .font(.subheadline)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - Stat Card

private struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
    }
}
