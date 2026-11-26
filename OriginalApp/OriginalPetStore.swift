import Foundation
import Combine

struct OriginalPersistedData: Codable {
    var selectedCharacter: PetCharacter = .chiikawa
    var affection: Int = 50
    var fullness: Int = 80
    var snacksFed: Int = 0
    var petsGiven: Int = 0
    var breakIntervalMinutes: Int = 30
    var isSoundEnabled: Bool = true
    var showDebugHUD: Bool = false
    var lastNote: String = "orig-v2.0.0"
}

final class OriginalPetStore: ObservableObject, PetSceneBridge {
    private static let storageKey = "com.sojubada.chiikawatv.original.v2"

    @Published var data: OriginalPersistedData { didSet { save() } }
    @Published var statusText: String = "쉬는 중"
    @Published var speechBubble: String? = nil
    @Published var isBreakOverlayPresented: Bool = false
    @Published var remainingBreakSeconds: Int = 1800

    let feedEvent = PassthroughSubject<SnackType, Never>()
    let petEvent = PassthroughSubject<Void, Never>()
    let celebrateEvent = PassthroughSubject<Void, Never>()
    let characterEvent = PassthroughSubject<PetCharacter, Never>()

    var activeCharacter: PetCharacter { data.selectedCharacter }

    private var timerCancellable: AnyCancellable?
    private var speechClearWorkItem: DispatchWorkItem?

    init() {
        if let raw = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(OriginalPersistedData.self, from: raw) {
            self.data = decoded
        } else {
            self.data = OriginalPersistedData()
        }
        self.remainingBreakSeconds = max(10, self.data.breakIntervalMinutes * 60)
        startClock()
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }

    private func startClock() {
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    private func tick() {
        guard !isBreakOverlayPresented else { return }
        if remainingBreakSeconds > 0 {
            remainingBreakSeconds -= 1
            if remainingBreakSeconds == 0 { triggerBreakReminder() }
        }
        if remainingBreakSeconds % 120 == 0 && data.fullness > 10 {
            data.fullness -= 1
        }
    }

    func sceneDidChangeMotionState(isWalking: Bool) {
        statusText = isWalking ? "산책 중" : "쉬는 중"
    }

    func sceneDidFinishAutonomousCycle() {}

    func selectCharacter(_ character: PetCharacter) {
        data.selectedCharacter = character
        data.lastNote = "char=\(character.rawValue)"
        characterEvent.send(character)
        showSpeech(character.koreanCatchphrase)
        if data.isSoundEnabled { SoundEngine.shared.playSelect() }
    }

    func feedSnack(_ snack: SnackType) {
        data.snacksFed += 1
        data.fullness = min(100, data.fullness + snack.hungerBoost)
        data.affection = min(100, data.affection + 4)
        data.lastNote = "feed=\(snack.rawValue)"
        statusText = "간식 냠냠"
        feedEvent.send(snack)
        showSpeech("\(snack.koreanName) 맛있다! \(snack.emoji)")
        if data.isSoundEnabled { SoundEngine.shared.playEat() }
    }

    func petCharacter() {
        data.petsGiven += 1
        data.affection = min(100, data.affection + 5)
        data.lastNote = "pet=#\(data.petsGiven)"
        statusText = "쓰담쓰담 행복"
        petEvent.send(())
        showSpeech(data.selectedCharacter.koreanCatchphrase + " ♥")
        if data.isSoundEnabled { SoundEngine.shared.playPet() }
    }

    func cycleBreakInterval() {
        let next = data.breakIntervalMinutes == 30 ? 60 : (data.breakIntervalMinutes == 60 ? 15 : 30)
        data.breakIntervalMinutes = next
        remainingBreakSeconds = next * 60
        data.lastNote = "break=\(next)m"
    }

    func triggerBreakReminder() {
        isBreakOverlayPresented = true
        statusText = "휴식 시간!"
        if data.isSoundEnabled { SoundEngine.shared.playBreakAlarm() }
    }

    func dismissBreakReminder() {
        isBreakOverlayPresented = false
        statusText = "쉬는 중"
        remainingBreakSeconds = max(10, data.breakIntervalMinutes * 60)
        showSpeech("스트레칭 완료! 다시 파이팅!")
    }

    func showSpeech(_ text: String, duration: TimeInterval = 3.0) {
        speechClearWorkItem?.cancel()
        speechBubble = text
        let item = DispatchWorkItem { [weak self] in self?.speechBubble = nil }
        speechClearWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: item)
    }

    var formattedBreakTimer: String {
        String(format: "%02d:%02d", remainingBreakSeconds / 60, remainingBreakSeconds % 60)
    }
}
