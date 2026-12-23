import SwiftUI

@main
struct MaisonFamilleApp: App {
    @StateObject private var store = FamilyStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}
