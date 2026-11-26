import SwiftUI

@main
struct ChiikawaTVApp: App {
    @StateObject private var store = OriginalPetStore()

    var body: some Scene {
        WindowGroup {
            OriginalContentView()
                .environmentObject(store)
        }
    }
}
