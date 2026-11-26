import Foundation
import Combine

struct EnglishPersistedData: Codable {
    var selectedCharacter: PetCharacter = .chiikawa
    var affection: Int = 55
    var fullness: Int = 80
    var starsEarned: Int = 0
    var quizStreak: Int = 0
    var totalTurns: Int = 0
    var interactionsSinceQuiz: Int = 0
    var breakIntervalMinutes: Int = 30
    var focusMode: StudyFocusMode = .smartMix
    var isSoundEnabled: Bool = true
    var isVoiceEnabled: Bool = true
    var showDebugHUD: Bool = false
    var progressMap: [String: ItemProgress] = [:]
    var lastNote: String = "eng-v2.0.0 ready"
}

final class EnglishPetStore: ObservableObject, PetSceneBridge {
    private static let storageKey = "com.sojubada.chiikawatv.english.v2"

    @Published var data: EnglishPersistedData { didSet { save() } }
    @Published var statusText: String = "Resting"
    @Published var speechBubble: String? = nil
    @Published var activeQuiz: ActiveQuiz? = nil
    @Published var quizFeedback: String? = nil
    @Published var quizWasCorrect: Bool? = nil
    @Published var isBreakOverlayPresented: Bool = false
    @Published var remainingBreakSeconds: Int = 1800

    let feedEvent = PassthroughSubject<SnackType, Never>()
    let petEvent = PassthroughSubject<Void, Never>()
    let celebrateEvent = PassthroughSubject<Void, Never>()
    let characterEvent = PassthroughSubject<PetCharacter, Never>()

    var activeCharacter: PetCharacter { data.selectedCharacter }

    private var timerCancellable: AnyCancellable?
    private var speechClearWorkItem: DispatchWorkItem?
    private var ambientCycleCounter = 0

    init() {
        if let raw = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(EnglishPersistedData.self, from: raw) {
            self.data = decoded
        } else {
            self.data = EnglishPersistedData()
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
        guard !isBreakOverlayPresented && activeQuiz == nil else { return }
        if remainingBreakSeconds > 0 {
            remainingBreakSeconds -= 1
            if remainingBreakSeconds == 0 { triggerBreakReminder() }
        }
        if remainingBreakSeconds % 120 == 0 && data.fullness > 10 {
            data.fullness -= 1
        }
    }

    func sceneDidChangeMotionState(isWalking: Bool) {
        statusText = isWalking ? "Strolling" : "Resting"
    }

    func sceneDidFinishAutonomousCycle() {
        guard activeQuiz == nil && !isBreakOverlayPresented else { return }
        ambientCycleCounter += 1
        // Every 3 autonomous walks, say a fun English sentence (natural immersion!)
        if ambientCycleCounter % 3 == 0 && speechBubble == nil {
            let line = LearningEngine.randomAmbientSentence(character: data.selectedCharacter)
            showSpeech(line, duration: 4.5, speak: false)
        }
    }

    func selectCharacter(_ character: PetCharacter) {
        data.selectedCharacter = character
        data.lastNote = "char=\(character.rawValue)"
        characterEvent.send(character)
        showSpeech("Hi! I am \(character.englishName)! \(character.englishCatchphrase)", speak: true)
        if data.isSoundEnabled { SoundEngine.shared.playSelect() }
    }

    func feedSnack(_ snack: SnackType) {
        data.fullness = min(100, data.fullness + snack.hungerBoost)
        data.affection = min(100, data.affection + 3)
        data.interactionsSinceQuiz += 1
        data.lastNote = "feed=\(snack.rawValue)"
        statusText = "Yummy Snack!"
        feedEvent.send(snack)
        showSpeech("Yummy \(snack.englishName)! Thank you! \(snack.emoji)", speak: true)
        if data.isSoundEnabled { SoundEngine.shared.playEat() }

        checkAutoQuizTrigger()
    }

    func petCharacter() {
        data.affection = min(100, data.affection + 4)
        data.interactionsSinceQuiz += 1
        data.lastNote = "pet_ok"
        statusText = "So Happy!"
        petEvent.send(())
        showSpeech("Hehe! That feels so gentle! ♥", speak: true)
        if data.isSoundEnabled { SoundEngine.shared.playPet() }

        checkAutoQuizTrigger()
    }

    private func checkAutoQuizTrigger() {
        // Naturally pop up a quick English challenge every 3 interactions!
        if data.interactionsSinceQuiz >= 3 {
            data.interactionsSinceQuiz = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
                guard let self = self, !self.isBreakOverlayPresented, self.activeQuiz == nil else { return }
                self.startEnglishQuiz()
            }
        }
    }

    func startEnglishQuiz() {
        data.totalTurns += 1
        let quiz = LearningEngine.pickNextQuiz(
            progressMap: data.progressMap,
            currentTurn: data.totalTurns,
            focusMode: data.focusMode
        )
        quizFeedback = nil
        quizWasCorrect = nil
        activeQuiz = quiz
        statusText = "English Quiz!"
        data.lastNote = "quiz=\(quiz.item.id)"

        if data.isVoiceEnabled {
            SoundEngine.shared.speakEnglish(quiz.item.prompt)
        }
    }

    func submitQuizAnswer(_ choice: String) {
        guard let quiz = activeQuiz, quizWasCorrect == nil else { return }
        var prog = data.progressMap[quiz.item.id] ?? ItemProgress()
        prog.lastTurnSeen = data.totalTurns

        if choice == quiz.item.answer {
            prog.correctCount += 1
            prog.masteryLevel = min(5, prog.masteryLevel + 1)
            prog.needsImmediateReview = false
            data.progressMap[quiz.item.id] = prog

            data.starsEarned += 1
            data.quizStreak += 1
            data.affection = min(100, data.affection + 8)
            quizWasCorrect = true
            quizFeedback = "Awesome! '\(quiz.item.answer)' — \(quiz.item.exampleSentence)"
            data.lastNote = "ok:\(quiz.item.answer) lv=\(prog.masteryLevel)"

            celebrateEvent.send(())
            if data.isSoundEnabled { SoundEngine.shared.playCorrect() }
            if data.isVoiceEnabled {
                SoundEngine.shared.speakEnglish("Awesome! \(quiz.item.answer). \(quiz.item.exampleSentence)")
            }
        } else {
            prog.wrongCount += 1
            prog.masteryLevel = max(0, prog.masteryLevel - 1)
            prog.needsImmediateReview = true
            data.progressMap[quiz.item.id] = prog

            data.quizStreak = 0
            quizWasCorrect = false
            quizFeedback = "Nice try! The answer is '\(quiz.item.answer)'. Hint: \(quiz.item.hint)"
            data.lastNote = "miss:\(quiz.item.answer) review=true"

            if data.isSoundEnabled { SoundEngine.shared.playTryAgain() }
            if data.isVoiceEnabled {
                SoundEngine.shared.speakEnglish("Nice try! The answer is \(quiz.item.answer). \(quiz.item.exampleSentence)")
            }
        }
    }

    func closeQuiz() {
        let wasRight = quizWasCorrect ?? false
        activeQuiz = nil
        quizFeedback = nil
        quizWasCorrect = nil
        statusText = "Resting"
        if wasRight {
            showSpeech("Yay! We earned a shiny star! ★", speak: false)
        } else {
            showSpeech("We will practice that word again soon!", speak: false)
        }
    }

    func speakCurrentQuizPrompt() {
        guard let quiz = activeQuiz else { return }
        SoundEngine.shared.speakEnglish(quiz.item.prompt)
    }

    func cycleFocusMode() {
        data.focusMode = data.focusMode.next
        data.lastNote = "mode=\(data.focusMode.rawValue)"
        showSpeech("Study mode: \(data.focusMode.rawValue)!", speak: true)
    }

    func cycleBreakInterval() {
        let next = data.breakIntervalMinutes == 30 ? 60 : (data.breakIntervalMinutes == 60 ? 15 : 30)
        data.breakIntervalMinutes = next
        remainingBreakSeconds = next * 60
        data.lastNote = "break=\(next)m"
    }

    func triggerBreakReminder() {
        isBreakOverlayPresented = true
        statusText = "Break Time!"
        if data.isSoundEnabled { SoundEngine.shared.playBreakAlarm() }
        if data.isVoiceEnabled {
            SoundEngine.shared.speakEnglish("Time for a short break! Stand up, stretch your arms, and drink some water!")
        }
    }

    func dismissBreakReminder() {
        isBreakOverlayPresented = false
        statusText = "Resting"
        remainingBreakSeconds = max(10, data.breakIntervalMinutes * 60)
        showSpeech("Great stretch! Let's play and learn!", speak: true)
    }

    func showSpeech(_ text: String, duration: TimeInterval = 3.5, speak: Bool = false) {
        speechClearWorkItem?.cancel()
        speechBubble = text
        if speak && data.isVoiceEnabled {
            SoundEngine.shared.speakEnglish(text)
        }
        let item = DispatchWorkItem { [weak self] in self?.speechBubble = nil }
        speechClearWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: item)
    }

    var formattedBreakTimer: String {
        String(format: "%02d:%02d", remainingBreakSeconds / 60, remainingBreakSeconds % 60)
    }

    var calendarMasteryPercent: Int {
        LearningEngine.calendarMasteryPercent(progressMap: data.progressMap)
    }

    var masteredWordsCount: Int {
        LearningEngine.totalMasteredCount(progressMap: data.progressMap)
    }

    var todayEnglishBanner: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
}
