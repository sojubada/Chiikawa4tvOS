import SwiftUI
import SpriteKit

struct EnglishContentView: View {
    @EnvironmentObject var store: EnglishPetStore
    @State private var scene: PetScene = {
        let s = PetScene()
        s.size = CGSize(width: 1920, height: 620)
        s.scaleMode = .resizeFill
        return s
    }()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.95, blue: 0.92),
                    Color(red: 0.91, green: 0.95, blue: 0.99)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                headerBar
                petStageArea
                controlDock
            }
            .padding(.horizontal, 56)
            .padding(.vertical, 32)

            if let quiz = store.activeQuiz {
                EnglishQuizOverlay(quiz: quiz)
                    .transition(.opacity)
            }

            if store.isBreakOverlayPresented {
                EnglishBreakOverlay()
                    .transition(.opacity)
            }
        }
        .onAppear { scene.bridge = store }
    }

    private var headerBar: some View {
        HStack(spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 14) {
                    Text("Chiikawa English Pet")
                        .font(.system(size: 42, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.22, green: 0.20, blue: 0.26))
                    Text("📅 \(store.todayEnglishBanner)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.12))
                        .cornerRadius(14)
                }

                Text("\(store.data.selectedCharacter.englishName) · \(store.statusText) · Next Quiz in \(max(1, 3 - store.data.interactionsSinceQuiz)) actions")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.36, green: 0.34, blue: 0.40))
            }

            Spacer()

            HStack(spacing: 16) {
                statPill(title: "Stars", value: "\(store.data.starsEarned) ★", icon: "star.fill", tint: .yellow)
                statPill(title: "Days/Months", value: "\(store.calendarMasteryPercent)%", icon: "calendar", tint: .purple)
                statPill(title: "Hearts", value: "\(store.data.affection)%", icon: "heart.fill", tint: .pink)
                statPill(title: "Break", value: store.formattedBreakTimer, icon: "timer", tint: .blue)
            }
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.88))
        .cornerRadius(24)
    }

    private func statPill(title: String, value: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(tint == .yellow ? .orange : tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 18, weight: .semibold)).foregroundColor(.secondary)
                Text(value).font(.system(size: 24, weight: .heavy, design: .monospaced)).foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(tint.opacity(0.14))
        .cornerRadius(14)
    }

    private var petStageArea: some View {
        ZStack(alignment: .top) {
            SpriteView(scene: scene, options: [.allowsTransparency])
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.45))
                .cornerRadius(32)

            if let bubble = store.speechBubble {
                Text(bubble)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.22, green: 0.20, blue: 0.26))
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
                    .padding(.top, 22)
            }

            if store.data.showDebugHUD {
                VStack {
                    Spacer()
                    HStack {
                        Text("DIAG: \(store.data.lastNote) | mastered=\(store.masteredWordsCount)/\(LearningEngine.curriculum.count) | streak=\(store.data.quizStreak)")
                            .font(.system(size: 20, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.65))
                            .cornerRadius(12)
                        Spacer()
                    }
                    .padding(16)
                }
            }
        }
    }

    private var controlDock: some View {
        VStack(spacing: 14) {
            // Row 1: Pet, Snacks, and Instant English Quiz!
            HStack(spacing: 16) {
                Button { store.startEnglishQuiz() } label: {
                    Label("Quiz Time!", systemImage: "sparkles")
                        .font(.system(size: 26, weight: .heavy))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 14)
                }
                .tint(.purple)

                Button { store.petCharacter() } label: {
                    Label("Pet", systemImage: "hand.wave.fill")
                        .font(.system(size: 26, weight: .bold))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                }
                .tint(.pink)

                ForEach(SnackType.allCases) { snack in
                    Button { store.feedSnack(snack) } label: {
                        Text("\(snack.emoji) \(snack.englishName)")
                            .font(.system(size: 26, weight: .bold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                    }
                }
            }

            // Row 2: Characters, Study Focus Mode, Voice, Break Timer
            HStack(spacing: 14) {
                ForEach(PetCharacter.allCases) { character in
                    Button { store.selectCharacter(character) } label: {
                        Text(character.englishName)
                            .font(.system(size: 22, weight: .bold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                    }
                    .tint(store.data.selectedCharacter == character ? character.accentColor : .gray)
                }

                Spacer()

                Button { store.cycleFocusMode() } label: {
                    Label(store.data.focusMode.rawValue, systemImage: "book.fill")
                        .font(.system(size: 22, weight: .bold))
                }
                .tint(.indigo)

                Button { store.cycleBreakInterval() } label: {
                    Label("\(store.data.breakIntervalMinutes)m", systemImage: "clock.arrow.circlepath")
                        .font(.system(size: 22, weight: .bold))
                }

                Button { store.data.isVoiceEnabled.toggle() } label: {
                    Label(store.data.isVoiceEnabled ? "Voice On" : "Voice Off", systemImage: store.data.isVoiceEnabled ? "waveform" : "speaker.slash")
                        .font(.system(size: 22, weight: .bold))
                }

                Button { store.data.showDebugHUD.toggle() } label: {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 22, weight: .bold))
                }
            }
        }
    }
}

struct EnglishQuizOverlay: View {
    @EnvironmentObject var store: EnglishPetStore
    let quiz: ActiveQuiz

    var body: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()

            VStack(spacing: 28) {
                HStack {
                    Text("\(quiz.item.category.badgeEmoji) \(quiz.item.category.rawValue) Challenge")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.45, green: 0.28, blue: 0.78))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(Color.purple.opacity(0.14))
                        .cornerRadius(16)

                    Spacer()

                    Button { store.speakCurrentQuizPrompt() } label: {
                        Label("Listen Again", systemImage: "speaker.wave.2.fill")
                            .font(.system(size: 24, weight: .bold))
                    }
                }

                Text(quiz.item.prompt)
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.16, green: 0.16, blue: 0.22))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                // 2x2 Big TV-Friendly Choice Grid
                VStack(spacing: 20) {
                    HStack(spacing: 24) {
                        choiceButton(quiz.choices[0])
                        choiceButton(quiz.choices[1])
                    }
                    HStack(spacing: 24) {
                        choiceButton(quiz.choices[2])
                        choiceButton(quiz.choices[3])
                    }
                }

                if let feedback = store.quizFeedback {
                    VStack(spacing: 18) {
                        Text(feedback)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(store.quizWasCorrect == true ? Color(red: 0.12, green: 0.56, blue: 0.28) : Color(red: 0.78, green: 0.34, blue: 0.12))
                            .multilineTextAlignment(.center)

                        Button { store.closeQuiz() } label: {
                            Text("Continue Playing! →")
                                .font(.system(size: 30, weight: .heavy))
                                .padding(.horizontal, 40)
                                .padding(.vertical, 16)
                        }
                        .tint(.green)
                    }
                    .padding(.top, 8)
                } else {
                    Text("💡 Hint: \(quiz.item.hint)")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .padding(48)
            .frame(maxWidth: 1320)
            .background(Color(red: 0.99, green: 0.98, blue: 0.96))
            .cornerRadius(36)
            .shadow(radius: 24)
        }
    }

    private func choiceButton(_ text: String) -> some View {
        let isAnswered = store.quizWasCorrect != nil
        let isCorrectAnswer = (text == quiz.item.answer)
        let tintColor: Color = {
            guard isAnswered else { return .blue }
            return isCorrectAnswer ? .green : .gray
        }()

        return Button {
            store.submitQuizAnswer(text)
        } label: {
            Text(text)
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .frame(width: 480, height: 84)
        }
        .tint(tintColor)
        .disabled(isAnswered)
    }
}

struct EnglishBreakOverlay: View {
    @EnvironmentObject var store: EnglishPetStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.80).ignoresSafeArea()
            VStack(spacing: 30) {
                Text("🌿 Time for a Happy Break!")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text("\(store.data.selectedCharacter.englishName): \"Close your eyes, stretch your arms up high, and drink a glass of water!\"")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.72))
                    .multilineTextAlignment(.center)
                Button { store.dismissBreakReminder() } label: {
                    Text("I'm Refreshed! Back to Play")
                        .font(.system(size: 34, weight: .heavy))
                        .padding(.horizontal, 44)
                        .padding(.vertical, 20)
                }
                .tint(.green)
            }
            .padding(60)
            .background(Color(red: 0.18, green: 0.22, blue: 0.28))
            .cornerRadius(36)
        }
    }
}
