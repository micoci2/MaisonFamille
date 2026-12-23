import SwiftUI

struct RoutinesView: View {
    @EnvironmentObject private var store: FamilyStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                introCard
                ForEach(RoutinePeriod.allCases) { period in
                    routineSection(period)
                }
                encouragement
            }
            .padding(.horizontal, 20)
            .padding(.top, 3)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var introCard: some View {
        HStack(spacing: 13) {
            Image(systemName: "checklist")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.lilac)
                .frame(width: 49, height: 49)
                .background(Color.lilac.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text("Les petits pense-bêtes")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text("Cochez au fur et à mesure, sans stress.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer(minLength: 0)
            Text("🌈")
                .font(.system(size: 27))
        }
        .padding(15)
        .background(Color.lilac.opacity(0.09), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
    }

    private func routineSection(_ period: RoutinePeriod) -> some View {
        let items = store.routines.filter { $0.period == period }
        let completed = items.filter(\.isDone).count

        return VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Image(systemName: period.symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(period.tint)
                SectionLabel(title: "Routine du \(period.rawValue.lowercased())", trailing: "\(completed)/\(items.count)")
            }
            SoftCard {
                VStack(spacing: 0) {
                    ForEach(items.indices, id: \.self) { index in
                        let item = items[index]
                        Button {
                            store.toggleRoutine(item)
                            softHaptic()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundStyle(item.isDone ? Color.mint : Color.secondaryInk.opacity(0.38))
                                    .contentTransition(.symbolEffect(.replace))
                                Text(item.name)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(item.isDone ? Color.secondaryInk : Color.ink)
                                    .strikethrough(item.isDone, color: Color.secondaryInk)
                                Spacer()
                                if item.isDone {
                                    Image(systemName: "sparkle")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(Color.sunshine)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if index < items.count - 1 {
                            Divider().overlay(Color.familyBackground).padding(.leading, 34)
                        }
                    }
                }
            }
            .overlay(alignment: .bottom) {
                GeometryReader { geometry in
                    Capsule()
                        .fill(period.tint)
                        .frame(width: geometry.size.width * (items.isEmpty ? 0 : CGFloat(completed) / CGFloat(items.count)), height: 3)
                        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: completed)
                }
                .frame(height: 3)
                .padding(.horizontal, 17)
                .padding(.bottom, 14)
            }
        }
    }

    private var encouragement: some View {
        HStack(spacing: 9) {
            Image(systemName: "heart.fill")
                .foregroundStyle(Color.coral)
            Text("Vous faites déjà un travail formidable.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.secondaryInk)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 1)
    }
}
