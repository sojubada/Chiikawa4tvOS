import SwiftUI
import SpriteKit

struct OriginalContentView: View {
    @EnvironmentObject var store: OriginalPetStore
    @State private var scene: PetScene = {
        let s = PetScene()
        s.size = CGSize(width: 1920, height: 640)
        s.scaleMode = .resizeFill
        return s
    }()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.96, blue: 0.90),
                    Color(red: 0.93, green: 0.96, blue: 0.98)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                headerBar
                petStageArea
                controlDock
            }
            .padding(.horizontal, 60)
            .padding(.vertical, 36)

            if store.isBreakOverlayPresented {
                OriginalBreakOverlay()
            }
        }
        .onAppear { scene.bridge = store }
    }

    private var headerBar: some View {
        HStack(spacing: 28) {
            VStack(alignment: .leading, spacing: 6) {
                Text("치이카와 TV 펫")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.22, green: 0.20, blue: 0.24))

                Text("\(store.data.selectedCharacter.koreanName) · \(store.statusText)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.35, green: 0.33, blue: 0.38))
            }

            Spacer()

            HStack(spacing: 22) {
                statPill(title: "친밀도", value: "\(store.data.affection)%", icon: "heart.fill", tint: .pink)
                statPill(title: "포만감", value: "\(store.data.fullness)%", icon: "fork.knife", tint: .orange)
                statPill(title: "휴식 알림", value: store.formattedBreakTimer, icon: "timer", tint: .blue)
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 18)
        .background(Color.white.opacity(0.85))
        .cornerRadius(24)
    }

    private func statPill(title: String, value: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 20, weight: .semibold)).foregroundColor(.secondary)
                Text(value).font(.system(size: 28, weight: .heavy, design: .monospaced)).foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(tint.opacity(0.12))
        .cornerRadius(16)
    }

    private var petStageArea: some View {
        ZStack(alignment: .top) {
            SpriteView(scene: scene, options: [.allowsTransparency])
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.45))
                .cornerRadius(32)

            if let bubble = store.speechBubble {
                Text(bubble)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.22, green: 0.20, blue: 0.24))
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
                    .padding(.top, 24)
            }

            if store.data.showDebugHUD {
                VStack {
                    Spacer()
                    HStack {
                        Text("DIAG: \(store.data.lastNote) | snacks=\(store.data.snacksFed) | pets=\(store.data.petsGiven)")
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
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                Button { store.petCharacter() } label: {
                    Label("쓰다듬기", systemImage: "hand.wave.fill")
                        .font(.system(size: 28, weight: .bold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                }
                .tint(.pink)

                ForEach(SnackType.allCases) { snack in
                    Button { store.feedSnack(snack) } label: {
                        Text("\(snack.emoji) \(snack.koreanName)")
                            .font(.system(size: 28, weight: .bold))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                    }
                }
            }

            HStack(spacing: 18) {
                ForEach(PetCharacter.allCases) { character in
                    Button { store.selectCharacter(character) } label: {
                        Text(character.koreanName)
                            .font(.system(size: 24, weight: .bold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                    }
                    .tint(store.data.selectedCharacter == character ? character.accentColor : .gray)
                }

                Spacer()

                Button { store.cycleBreakInterval() } label: {
                    Label("휴식 \(store.data.breakIntervalMinutes)분", systemImage: "clock.arrow.circlepath")
                        .font(.system(size: 24, weight: .bold))
                }

                Button { store.triggerBreakReminder() } label: {
                    Label("휴식 테스트", systemImage: "bell.fill")
                        .font(.system(size: 24, weight: .bold))
                }

                Button { store.data.isSoundEnabled.toggle() } label: {
                    Image(systemName: store.data.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 26, weight: .bold))
                }

                Button { store.data.showDebugHUD.toggle() } label: {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 24, weight: .bold))
                }
            }
        }
    }
}

struct OriginalBreakOverlay: View {
    @EnvironmentObject var store: OriginalPetStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 32) {
                Text("🌿 잠시 쉬어갈 시간이에요!")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text("\(store.data.selectedCharacter.koreanName): \"눈을 감고 어깨를 쭉 펴봐요! 물도 한 잔 마셔요!\"")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.72))
                    .multilineTextAlignment(.center)
                Button { store.dismissBreakReminder() } label: {
                    Text("휴식 완료! 다시 돌아가기")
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
