import SwiftUI

struct TasksView: View {
    @EnvironmentObject private var store: FamilyStore
    @State private var celebrating = false

    private var mamanPoints: Int {
        store.houseTasks.filter { $0.isDone && $0.assignee == "Maman" }.reduce(0) { $0 + $1.points }
    }

    private var papaPoints: Int {
        store.houseTasks.filter { $0.isDone && $0.assignee == "Papa" }.reduce(0) { $0 + $1.points }
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 19) {
                    scoreCard
                    HStack(spacing: 11) {
                        parentCard(name: "Maman", symbol: "heart.fill", tint: .coral, score: mamanPoints)
                        parentCard(name: "Papa", symbol: "bolt.fill", tint: .blue, score: papaPoints)
                    }
                    SectionLabel(title: "Défis du jour", trailing: "\(store.houseTasks.filter(\.isDone).count)/\(store.houseTasks.count) terminés")
                    VStack(spacing: 10) {
                        ForEach(store.houseTasks) { task in
                            taskRow(task)
                        }
                    }
                    rewardCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 3)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            if celebrating {
                CelebrationBurst()
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }
        }
    }

    private var scoreCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(Color.sunshine.opacity(0.2)).frame(width: 55, height: 55)
                Image(systemName: "star.fill")
                    .font(.system(size: 25))
                    .foregroundStyle(Color.sunshine)
                    .symbolEffect(.bounce, value: store.points)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("La famille assure !")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text("Des points pour chaque coup de main")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(store.points)")
                    .font(.system(size: 25, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                    .contentTransition(.numericText())
                Text("POINTS")
                    .font(.system(size: 8, weight: .heavy, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(Color.secondaryInk)
            }
        }
        .padding(16)
        .background(Color.sunshine.opacity(0.13), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
    }

    private func parentCard(name: String, symbol: String, tint: Color, score: Int) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 7) {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(tint)
                Text(name)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(score)")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text("pts")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func taskRow(_ task: HouseTask) -> some View {
        Button {
            let isCompleting = !task.isDone
            store.toggleTask(task)
            if isCompleting {
                softHaptic()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.62)) {
                    celebrating = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                    withAnimation(.easeOut(duration: 0.35)) {
                        celebrating = false
                    }
                }
            } else {
                softHaptic()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 23, weight: .medium))
                    .foregroundStyle(task.isDone ? Color.mint : Color.secondaryInk.opacity(0.38))
                    .contentTransition(.symbolEffect(.replace))
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.name)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? Color.secondaryInk : Color.ink)
                    Text(task.assignee)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(task.assignee == "Maman" ? Color.coral : Color.blue)
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                    Text("+\(task.points)")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(task.isDone ? Color.secondaryInk : Color.sunshine)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background((task.isDone ? Color.secondaryInk : Color.sunshine).opacity(0.12), in: Capsule())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var rewardCard: some View {
        HStack(spacing: 12) {
            Text(store.points >= 50 ? "🏆" : "🎁")
                .font(.system(size: 26))
            VStack(alignment: .leading, spacing: 3) {
                Text(store.points >= 50 ? "Super équipe !" : "Objectif : 50 points")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text(store.points >= 50 ? "Vous avez gagné votre récompense !" : "Une histoire en plus ce soir ?")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer()
            ProgressView(value: min(Double(store.points) / 50, 1))
                .tint(Color.sunshine)
                .frame(width: 54)
        }
        .padding(15)
        .background(Color.sunshine.opacity(0.11), in: RoundedRectangle(cornerRadius: 19, style: .continuous))
    }
}

private struct CelebrationBurst: View {
    private let stars: [(CGFloat, CGFloat, CGFloat, Color)] = [
        (0.17, 0.26, 24, .orange), (0.82, 0.2, 20, .purple),
        (0.25, 0.72, 17, .blue), (0.76, 0.68, 25, .pink),
        (0.5, 0.34, 15, .green), (0.52, 0.83, 19, .orange)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(stars.indices, id: \.self) { index in
                let star = stars[index]
                Image(systemName: "sparkle")
                    .font(.system(size: star.2, weight: .bold))
                    .foregroundStyle(star.3)
                    .position(x: proxy.size.width * star.0, y: proxy.size.height * star.1)
                    .transition(.scale(scale: 0.2).combined(with: .opacity))
            }
        }
        .background(Color.sunshine.opacity(0.04))
        .accessibilityHidden(true)
    }
}
