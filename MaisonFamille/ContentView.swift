import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var store: FamilyStore
    @State private var selectedTab: FamilyTab = .journal

    var body: some View {
        VStack(spacing: 0) {
            header
            Group {
                switch selectedTab {
                case .journal: JournalView()
                case .groceries: CoursesView()
                case .tasks: TasksView()
                case .routines: RoutinesView()
                }
            }
            .id(selectedTab)
            .transition(.opacity.combined(with: .move(edge: .trailing)))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            tabBar
        }
        .background(Color.familyBackground.ignoresSafeArea())
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: selectedTab)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.coral.opacity(0.14))
                    .frame(width: 54, height: 54)
                Image(systemName: selectedTab.symbol)
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(Color.coral)
                    .contentTransition(.symbolEffect(.replace))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedTab.title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                    .contentTransition(.numericText())
                Text(selectedTab.subtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer()
            Image(systemName: "sun.max.fill")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Color.sunshine)
                .symbolEffect(.pulse, isActive: true)
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
        .padding(.bottom, 18)
    }

    private var tabBar: some View {
        HStack(spacing: 5) {
            ForEach(FamilyTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    selectedTab = tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 19, weight: .semibold))
                            .symbolEffect(.bounce, value: isSelected)
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? Color.coral : Color.secondaryInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        if isSelected {
                            Capsule().fill(Color.coral.opacity(0.11))
                                .matchedGeometryEffect(id: "selectedTab", in: tabAnimation)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 23, style: .continuous)
                .stroke(Color.ink.opacity(0.05), lineWidth: 1)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 7)
        .background(Color.familyBackground)
    }

    @Namespace private var tabAnimation
}

extension Color {
    static let familyBackground = Color(red: 0.98, green: 0.965, blue: 0.935)
    static let ink = Color(red: 0.20, green: 0.22, blue: 0.28)
    static let secondaryInk = Color(red: 0.52, green: 0.53, blue: 0.57)
    static let coral = Color(red: 0.96, green: 0.39, blue: 0.32)
    static let sunshine = Color(red: 0.98, green: 0.72, blue: 0.25)
    static let mint = Color(red: 0.33, green: 0.71, blue: 0.58)
    static let lilac = Color(red: 0.57, green: 0.47, blue: 0.82)
}

struct SectionLabel: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
        }
    }
}

struct SoftCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(17)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.ink.opacity(0.045), lineWidth: 1)
            }
    }
}

func softHaptic() {
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
}
