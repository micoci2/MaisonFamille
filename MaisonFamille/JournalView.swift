import SwiftUI

struct JournalView: View {
    @EnvironmentObject private var store: FamilyStore
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    private let moods = [("Heureux", "face.smiling.fill", Color.orange), ("Calme", "face.smiling", Color.blue), ("Fatigué", "moon.zzz.fill", Color.indigo), ("Grognon", "cloud.fill", Color.purple)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                dateBanner
                SectionLabel(title: "Un petit suivi", trailing: "Touchez pour noter")
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(JournalKind.allCases.filter { $0 != .nap }) { kind in
                        journalButton(kind)
                    }
                }
                napCard
                moodCard
                recentEntries
            }
            .padding(.horizontal, 20)
            .padding(.top, 3)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var dateBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 20))
                .foregroundStyle(Color.coral)
            VStack(alignment: .leading, spacing: 3) {
                Text("Chaque jour est une aventure !")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR"))).capitalized)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer()
            Text("✦")
                .font(.system(size: 23, weight: .bold))
                .foregroundStyle(Color.sunshine)
        }
        .padding(16)
        .background(Color.coral.opacity(0.08), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func journalButton(_ kind: JournalKind) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                store.addJournalEntry(kind)
            }
            softHaptic()
        } label: {
            VStack(alignment: .leading, spacing: 15) {
                Image(systemName: kind.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(kind.tint)
                    .frame(width: 45, height: 45)
                    .background(kind.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                HStack {
                    Text(kind.rawValue)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ink)
                    Spacer(minLength: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(kind.tint)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 21, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .stroke(Color.ink.opacity(0.045), lineWidth: 1)
            }
        }
        .buttonStyle(SpringButtonStyle())
    }

    private var napCard: some View {
        SoftCard {
            HStack(spacing: 14) {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(Color.lilac)
                    .frame(width: 48, height: 48)
                    .background(Color.lilac.opacity(0.13), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.napStartedAt == nil ? "Chrono dodo" : "Bonne sieste !")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ink)
                    if let napStartedAt = store.napStartedAt {
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(context.date.timeIntervalSince(napStartedAt).formattedDuration)
                                .font(.system(size: 13, weight: .semibold, design: .rounded).monospacedDigit())
                                .foregroundStyle(Color.lilac)
                        }
                    } else {
                        Text("Lancer le minuteur")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.secondaryInk)
                    }
                }
                Spacer()
                Button {
                    store.toggleNap()
                    softHaptic()
                } label: {
                    Image(systemName: store.napStartedAt == nil ? "play.fill" : "stop.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(store.napStartedAt == nil ? Color.lilac : Color.coral, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(store.napStartedAt == nil ? "Démarrer la sieste" : "Terminer la sieste")
            }
        }
    }

    private var moodCard: some View {
        SoftCard {
            VStack(alignment: .leading, spacing: 15) {
                SectionLabel(title: "Comment va bébé ?", trailing: store.mood ?? "Choisir une humeur")
                HStack(spacing: 0) {
                    ForEach(moods, id: \.0) { mood in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                                store.setMood(mood.0)
                            }
                            softHaptic()
                        } label: {
                            VStack(spacing: 7) {
                                Image(systemName: mood.1)
                                    .font(.system(size: 23))
                                    .foregroundStyle(mood.2)
                                    .symbolEffect(.bounce, value: store.mood == mood.0)
                                Text(mood.0)
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .foregroundStyle(store.mood == mood.0 ? Color.ink : Color.secondaryInk)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(store.mood == mood.0 ? mood.2.opacity(0.1) : .clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var recentEntries: some View {
        let todayEntries = store.journalEntries.filter { Calendar.current.isDateInToday($0.date) }
        return Group {
            if !todayEntries.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel(title: "Aujourd'hui", trailing: "\(todayEntries.count) moments")
                    ForEach(todayEntries.prefix(5)) { entry in
                        HStack(spacing: 10) {
                            Image(systemName: entry.kind.symbol)
                                .foregroundStyle(entry.kind.tint)
                                .frame(width: 30)
                            Text(entry.kind.rawValue)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text(entry.date.formatted(date: .omitted, time: .shortened))
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.secondaryInk)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(.top, 2)
            }
        }
    }
}

private struct SpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

private extension TimeInterval {
    var formattedDuration: String {
        let seconds = max(0, Int(self))
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds / 60) % 60, seconds % 60)
    }
}
