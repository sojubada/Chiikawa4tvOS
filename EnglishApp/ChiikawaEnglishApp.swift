import SwiftUI

@main
struct ChiikawaEnglishApp: App {
    @StateObject private var store = EnglishPetStore()

    var body: some Scene {
        WindowGroup {
            EnglishContentView()
                .environmentObject(store)
        }
    }
}
