import SpriteKit
import Combine

protocol PetSceneBridge: AnyObject {
    var activeCharacter: PetCharacter { get }
    var feedEvent: PassthroughSubject<SnackType, Never> { get }
    var petEvent: PassthroughSubject<Void, Never> { get }
    var celebrateEvent: PassthroughSubject<Void, Never> { get }
    var characterEvent: PassthroughSubject<PetCharacter, Never> { get }
    func sceneDidChangeMotionState(isWalking: Bool)
    func sceneDidFinishAutonomousCycle()
}

/// 자율 산책, 간식 먹기, 쓰다듬기 하트, 친구 캐릭터 배경 산책을 담당하는 네이티브 SpriteKit 씬
final class PetScene: SKScene {
    private var petNode: SKSpriteNode!
    private var shadowNode: SKShapeNode!
    private var friendNode: SKSpriteNode?
    private var friendShadowNode: SKShapeNode?
    private var activeSnackNode: SKSpriteNode?

    private var currentCharacter: PetCharacter = .chiikawa
    private var companionCharacter: PetCharacter = .hachiware
    private var isBusy = false
    private var lastDecisionTime: TimeInterval = 0
    private var lastFriendDecisionTime: TimeInterval = 0
    private var cancellables = Set<AnyCancellable>()

    weak var bridge: PetSceneBridge?

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        setupEnvironment()
        setupPets()
        bindBridge()
    }

    private func setupEnvironment() {
        removeAllChildren()

        let floor = SKShapeNode(rectOf: CGSize(width: 2400, height: 180))
        floor.fillColor = UIColor(red: 0.76, green: 0.90, blue: 0.70, alpha: 0.50)
        floor.strokeColor = .clear
        floor.position = CGPoint(x: size.width / 2, y: 90)
        floor.zPosition = -10
        floor.name = "floor"
        addChild(floor)
    }

    private func setupPets() {
        // 배경에서 함께 노는 친구 캐릭터
        let fShadow = SKShapeNode(ellipseOf: CGSize(width: 90, height: 20))
        fShadow.fillColor = UIColor.black.withAlphaComponent(0.12)
        fShadow.strokeColor = .clear
        fShadow.zPosition = 0
        addChild(fShadow)
        friendShadowNode = fShadow

        let fTex = PixelArtFactory.texture(for: companionCharacter, frame: 0)
        let fNode = SKSpriteNode(texture: fTex)
        fNode.setScale(0.95)
        fNode.alpha = 0.92
        fNode.position = CGPoint(x: size.width * 0.25, y: 195)
        fNode.zPosition = 2
        addChild(fNode)
        friendNode = fNode

        // 메인 캐릭터
        shadowNode = SKShapeNode(ellipseOf: CGSize(width: 120, height: 28))
        shadowNode.fillColor = UIColor.black.withAlphaComponent(0.18)
        shadowNode.strokeColor = .clear
        shadowNode.zPosition = 3
        addChild(shadowNode)

        let tex = PixelArtFactory.texture(for: currentCharacter, frame: 0)
        petNode = SKSpriteNode(texture: tex)
        petNode.setScale(1.35)
        petNode.position = CGPoint(x: size.width / 2, y: 210)
        petNode.zPosition = 5
        addChild(petNode)
        syncShadows()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        if let floor = childNode(withName: "floor") {
            floor.position = CGPoint(x: size.width / 2, y: 90)
        }
        if let pet = petNode {
            pet.position.x = min(max(180, pet.position.x), max(180, size.width - 180))
        }
        if let friend = friendNode {
            friend.position.x = min(max(160, friend.position.x), max(160, size.width - 160))
        }
        syncShadows()
    }

    private func bindBridge() {
        guard let bridge = bridge else { return }
        currentCharacter = bridge.activeCharacter
        refreshCompanion()
        updateTexture(frame: 0)

        bridge.characterEvent
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newChar in
                self?.currentCharacter = newChar
                self?.refreshCompanion()
                self?.updateTexture(frame: 0)
                self?.playBounce()
            }
            .store(in: &cancellables)

        bridge.feedEvent
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snack in
                self?.spawnAndEatSnack(snack)
            }
            .store(in: &cancellables)

        bridge.petEvent
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.reactToPetting()
            }
            .store(in: &cancellables)

        bridge.celebrateEvent
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.celebrateQuizWin()
            }
            .store(in: &cancellables)
    }

    private func refreshCompanion() {
        let others = PetCharacter.allCases.filter { $0 != currentCharacter }
        companionCharacter = others.first ?? .hachiware
        friendNode?.texture = PixelArtFactory.texture(for: companionCharacter, frame: 0)
    }

    override func update(_ currentTime: TimeInterval) {
        syncShadows()

        if currentTime - lastFriendDecisionTime > 5.0 {
            lastFriendDecisionTime = currentTime
            moveCompanion()
        }

        guard !isBusy else { return }
        if currentTime - lastDecisionTime > 3.6 {
            lastDecisionTime = currentTime
            decideNextAutonomousAction()
        }
    }

    private func syncShadows() {
        if let pet = petNode, let shadow = shadowNode {
            shadow.position = CGPoint(x: pet.position.x, y: 125)
        }
        if let friend = friendNode, let fShadow = friendShadowNode {
            fShadow.position = CGPoint(x: friend.position.x, y: 132)
        }
    }

    private func updateTexture(frame: Int) {
        petNode?.texture = PixelArtFactory.texture(for: currentCharacter, frame: frame)
    }

    private func moveCompanion() {
        guard let friend = friendNode else { return }
        let minX: CGFloat = 180
        let maxX: CGFloat = max(420, size.width - 180)
        let targetX = CGFloat.random(in: minX...maxX)
        let dist = abs(targetX - friend.position.x)
        let duration = TimeInterval(max(1.0, dist / 140.0))
        friend.xScale = (targetX < friend.position.x) ? -0.95 : 0.95

        let move = SKAction.moveTo(x: targetX, duration: duration)
        move.timingMode = .easeInEaseOut
        friend.run(move)
    }

    private func decideNextAutonomousAction() {
        let roll = Int.random(in: 0..<10)
        if roll < 7 {
            let minX: CGFloat = 200
            let maxX: CGFloat = max(400, size.width - 200)
            let targetX = CGFloat.random(in: minX...maxX)
            walkTo(x: targetX) { [weak self] in
                self?.bridge?.sceneDidChangeMotionState(isWalking: false)
                self?.bridge?.sceneDidFinishAutonomousCycle()
            }
        } else {
            bridge?.sceneDidChangeMotionState(isWalking: false)
            playBounce()
            bridge?.sceneDidFinishAutonomousCycle()
        }
    }

    private func walkTo(x targetX: CGFloat, completion: @escaping () -> Void) {
        isBusy = true
        bridge?.sceneDidChangeMotionState(isWalking: true)
        let distance = abs(targetX - petNode.position.x)
        let duration = TimeInterval(max(0.6, distance / 220.0))

        petNode.xScale = (targetX < petNode.position.x) ? -1.35 : 1.35

        let stepAnim = SKAction.repeatForever(
            SKAction.sequence([
                SKAction.run { [weak self] in self?.updateTexture(frame: 1) },
                SKAction.wait(forDuration: 0.16),
                SKAction.run { [weak self] in self?.updateTexture(frame: 0) },
                SKAction.wait(forDuration: 0.16)
            ])
        )
        petNode.run(stepAnim, withKey: "walkAnim")

        let move = SKAction.moveTo(x: targetX, duration: duration)
        move.timingMode = .easeInEaseOut
        petNode.run(move) { [weak self] in
            self?.petNode.removeAction(forKey: "walkAnim")
            self?.updateTexture(frame: 0)
            self?.isBusy = false
            completion()
        }
    }

    private func spawnAndEatSnack(_ snack: SnackType) {
        activeSnackNode?.removeFromParent()

        let snackTex = PixelArtFactory.snackTexture(for: snack)
        let node = SKSpriteNode(texture: snackTex)
        let targetX = CGFloat.random(in: 240...max(480, size.width - 240))
        node.position = CGPoint(x: targetX, y: size.height - 160)
        node.zPosition = 4
        addChild(node)
        activeSnackNode = node

        let drop = SKAction.moveTo(y: 165, duration: 0.45)
        drop.timingMode = .easeIn
        node.run(drop) { [weak self] in
            guard let self = self else { return }
            self.walkTo(x: targetX) {
                self.isBusy = true
                self.updateTexture(frame: 2)
                self.spawnParticles(symbol: "♥", color: UIColor(red: 1.0, green: 0.42, blue: 0.56, alpha: 1), count: 4)
                let chew = SKAction.sequence([
                    SKAction.moveBy(x: 0, y: 18, duration: 0.12),
                    SKAction.moveBy(x: 0, y: -18, duration: 0.12)
                ])
                self.petNode.run(SKAction.repeat(chew, count: 3)) {
                    self.activeSnackNode?.removeFromParent()
                    self.activeSnackNode = nil
                    self.updateTexture(frame: 0)
                    self.isBusy = false
                    self.bridge?.sceneDidChangeMotionState(isWalking: false)
                }
            }
        }
    }

    private func reactToPetting() {
        petNode.removeAction(forKey: "walkAnim")
        isBusy = true
        updateTexture(frame: 2)
        spawnParticles(symbol: "♥", color: UIColor(red: 1.0, green: 0.42, blue: 0.56, alpha: 1), count: 6)
        playBounce()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { [weak self] in
            self?.updateTexture(frame: 0)
            self?.isBusy = false
            self?.bridge?.sceneDidChangeMotionState(isWalking: false)
        }
    }

    private func celebrateQuizWin() {
        updateTexture(frame: 2)
        spawnParticles(symbol: "★", color: UIColor(red: 1.0, green: 0.78, blue: 0.16, alpha: 1), count: 8)
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 40, duration: 0.16),
            SKAction.moveBy(x: 0, y: -40, duration: 0.16)
        ])
        petNode.run(SKAction.repeat(jump, count: 2)) { [weak self] in
            self?.updateTexture(frame: 0)
        }
    }

    private func playBounce() {
        let up = SKAction.moveBy(x: 0, y: 26, duration: 0.14)
        up.timingMode = .easeOut
        let down = SKAction.moveBy(x: 0, y: -26, duration: 0.14)
        down.timingMode = .easeIn
        petNode.run(SKAction.sequence([up, down]))
    }

    private func spawnParticles(symbol: String, color: UIColor, count: Int) {
        for i in 0..<count {
            let label = SKLabelNode(text: symbol)
            label.fontName = "AvenirNext-Bold"
            label.fontSize = 38
            label.fontColor = color
            label.position = CGPoint(
                x: petNode.position.x + CGFloat.random(in: -65...65),
                y: petNode.position.y + 85
            )
            label.zPosition = 20
            addChild(label)

            let wait = SKAction.wait(forDuration: Double(i) * 0.07)
            let floatUp = SKAction.moveBy(x: CGFloat.random(in: -24...24), y: 120, duration: 0.95)
            let fade = SKAction.fadeOut(withDuration: 0.95)
            label.run(SKAction.sequence([wait, SKAction.group([floatUp, fade]), SKAction.removeFromParent()]))
        }
    }
}
