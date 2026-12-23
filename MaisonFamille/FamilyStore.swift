import Foundation
import SwiftUI

enum JournalKind: String, Codable, CaseIterable, Identifiable {
    case meal = "Repas"
    case bottle = "Biberon"
    case nap = "Sieste"
    case diaper = "Change"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .meal: return "fork.knife"
        case .bottle: return "waterbottle.fill"
        case .nap: return "moon.zzz.fill"
        case .diaper: return "sparkles"
        }
    }

    var tint: Color {
        switch self {
        case .meal: return .orange
        case .bottle: return .blue
        case .nap: return .indigo
        case .diaper: return .pink
        }
    }
}

struct JournalEntry: Identifiable, Codable {
    var id = UUID()
    var kind: JournalKind
    var date = Date()
}

enum GroceryCategory: String, Codable, CaseIterable, Identifiable {
    case baby = "Bébé"
    case fresh = "Frais"
    case home = "Maison"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .baby: return "face.smiling"
        case .fresh: return "carrot.fill"
        case .home: return "house.fill"
        }
    }

    var tint: Color {
        switch self {
        case .baby: return .purple
        case .fresh: return .green
        case .home: return .blue
        }
    }
}

struct GroceryItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var category: GroceryCategory
    var isChecked = false
}

struct HouseTask: Identifiable, Codable {
    var id = UUID()
    var name: String
    var assignee: String
    var points: Int
    var isDone = false
}

enum RoutinePeriod: String, Codable, CaseIterable, Identifiable {
    case morning = "Matin"
    case evening = "Soir"

    var id: String { rawValue }
    var symbol: String { self == .morning ? "sun.max.fill" : "moon.stars.fill" }
    var tint: Color { self == .morning ? .orange : .indigo }
}

struct RoutineItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var period: RoutinePeriod
    var isDone = false
}

enum FamilyTab: String, CaseIterable, Identifiable {
    case journal = "Journal"
    case groceries = "Courses"
    case tasks = "Maison"
    case routines = "Routines"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .journal: return "heart.text.clipboard"
        case .groceries: return "basket.fill"
        case .tasks: return "sparkles"
        case .routines: return "checklist"
        }
    }

    var title: String {
        switch self {
        case .journal: return "Le petit journal"
        case .groceries: return "Les courses"
        case .tasks: return "Défis maison"
        case .routines: return "Nos routines"
        }
    }

    var subtitle: String {
        switch self {
        case .journal: return "Les petits moments comptent"
        case .groceries: return "La liste de toute la famille"
        case .tasks: return "En équipe, tout est plus léger"
        case .routines: return "Prêts pour une belle journée"
        }
    }
}

@MainActor
final class FamilyStore: ObservableObject {
    @Published private(set) var journalEntries: [JournalEntry]
    @Published private(set) var groceries: [GroceryItem]
    @Published private(set) var houseTasks: [HouseTask]
    @Published private(set) var routines: [RoutineItem]
    @Published private(set) var mood: String?
    @Published private(set) var napStartedAt: Date?

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()

    init() {
        let today = Self.todayOrdinal
        journalEntries = Self.load([JournalEntry].self, key: "journalEntries") ?? []
        groceries = Self.load([GroceryItem].self, key: "groceries") ?? Self.initialGroceries
        let savedTasks = Self.load([HouseTask].self, key: "houseTasks") ?? Self.initialTasks
        let shouldResetTasks = defaults.integer(forKey: "taskResetDay") != today
        houseTasks = shouldResetTasks
            ? savedTasks.map { task in
                var task = task
                task.isDone = false
                return task
            }
            : savedTasks
        let savedRoutines = Self.load([RoutineItem].self, key: "routines") ?? Self.initialRoutines
        let shouldResetRoutines = defaults.integer(forKey: "routineResetDay") != today
        routines = shouldResetRoutines
            ? savedRoutines.map { item in
                var item = item
                item.isDone = false
                return item
            }
            : savedRoutines
        mood = defaults.integer(forKey: "moodSetDay") == today ? defaults.string(forKey: "familyMood") : nil
        napStartedAt = defaults.object(forKey: "napStartedAt") as? Date
        if shouldResetTasks {
            save(houseTasks, key: "houseTasks")
            defaults.set(today, forKey: "taskResetDay")
        }
        if shouldResetRoutines {
            save(routines, key: "routines")
            defaults.set(today, forKey: "routineResetDay")
        }
    }

    var points: Int {
        houseTasks.filter(\.isDone).reduce(0) { $0 + $1.points }
    }

    func addJournalEntry(_ kind: JournalKind) {
        journalEntries.insert(JournalEntry(kind: kind), at: 0)
        save(journalEntries, key: "journalEntries")
    }

    func setMood(_ newMood: String) {
        mood = newMood
        defaults.set(newMood, forKey: "familyMood")
        defaults.set(Self.todayOrdinal, forKey: "moodSetDay")
    }

    func toggleNap() {
        if napStartedAt == nil {
            napStartedAt = Date()
            addJournalEntry(.nap)
        } else {
            napStartedAt = nil
        }
        defaults.set(napStartedAt, forKey: "napStartedAt")
    }

    func addGrocery(name: String, category: GroceryCategory) {
        let item = GroceryItem(name: name, category: category)
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
            groceries.insert(item, at: 0)
        }
        save(groceries, key: "groceries")
    }

    func toggleGrocery(_ item: GroceryItem) {
        guard let index = groceries.firstIndex(where: { $0.id == item.id }) else { return }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.76)) {
            groceries[index].isChecked.toggle()
        }
        save(groceries, key: "groceries")
    }

    func toggleTask(_ task: HouseTask) {
        guard let index = houseTasks.firstIndex(where: { $0.id == task.id }) else { return }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) {
            houseTasks[index].isDone.toggle()
        }
        save(houseTasks, key: "houseTasks")
    }

    func toggleRoutine(_ item: RoutineItem) {
        guard let index = routines.firstIndex(where: { $0.id == item.id }) else { return }
        withAnimation(.spring(response: 0.38, dampingFraction: 0.76)) {
            routines[index].isDone.toggle()
        }
        save(routines, key: "routines")
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        do {
            defaults.set(try encoder.encode(value), forKey: key)
        } catch {
            NSLog("Impossible de sauvegarder %@ : %@", key, error.localizedDescription)
        }
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            NSLog("Impossible de lire %@ : %@", key, error.localizedDescription)
            return nil
        }
    }

    private static var todayOrdinal: Int {
        Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
    }

    private static let initialGroceries = [
        GroceryItem(name: "Compotes", category: .baby),
        GroceryItem(name: "Lait", category: .fresh),
        GroceryItem(name: "Lessive douce", category: .home)
    ]

    private static let initialTasks = [
        HouseTask(name: "Ranger les jouets", assignee: "Maman", points: 10),
        HouseTask(name: "Préparer le dîner", assignee: "Papa", points: 15),
        HouseTask(name: "Lancer une lessive", assignee: "Maman", points: 10),
        HouseTask(name: "Mettre la table", assignee: "Papa", points: 5)
    ]

    private static let initialRoutines = [
        RoutineItem(name: "Préparer le sac à langer", period: .morning),
        RoutineItem(name: "Prendre le doudou", period: .morning),
        RoutineItem(name: "Donner les médicaments", period: .morning),
        RoutineItem(name: "Préparer le pyjama", period: .evening),
        RoutineItem(name: "Vérifier les médicaments", period: .evening),
        RoutineItem(name: "Recharger le babyphone", period: .evening)
    ]
}
