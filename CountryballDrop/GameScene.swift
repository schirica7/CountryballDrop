//
//  GameScene.swift
//  CountryballDrop
//
//  Created by Stefan Chirica on 3/14/23.
//

import SpriteKit
import GameplayKit
import GoogleMobileAds

class GameScene: GameScreen, SKPhysicsContactDelegate {
    private static let settlingDuration: TimeInterval = 0.5
    private static let settlingDistance: CGFloat = 2
    private var previousUpdateTime: TimeInterval?
    private var prizeReady = false

    // Variables
    private var label = SKLabelNode()
    var timerLabel = SKLabelNode(text: "Time: 0:00")
    var minutes = 0
    var hours = 0
    var counter = 0 {
        didSet {
            if counter >= 60 {
                minutes += 1
                counter = 0
                if minutes >= 60 {
                    hours += 1
                    minutes = 0
                }
            }
            self.timerLabel.text = String(format: "Time: %02d:%02d:%02d", hours, minutes, counter)
        }
    }
    
    var spawnHeight = 0.85
    var maxHeight = 0.8
    var warningHeight = 0.6
    
    var balls = [Countryball]()
    let names = ["vatican", "luxembourg", "netherlands", "ireland", "uk",
                 "poland", "germany", "ukraine", "russia", "world"]
    
    var inMenu = false
    
    var showNames = true
    var nameButton = SKSpriteNode()
    
    var backgroundMusic = SKAudioNode()
    var muteButton = SKSpriteNode()
    var muted = false
    
    var soundEffects = SKAudioNode()
    var muteSoundEffectsButton = SKSpriteNode()
    var mutedSoundEffects = false
    var playSoundEffects = true
    
    var max = SKNode()
    var warning = SKNode()
    
    let feedbackGen = UINotificationFeedbackGenerator()
    
    var resetButton = SKSpriteNode()
    
    override func didMove(to view: SKView) {
        //Setting up the map
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame)
        physicsWorld.contactDelegate = self
        
        backgroundColor = UIColor(red: 158/255, green: 217/255, blue: 218/255, alpha: 1)
        
        let bottomSize = CGSize(width: self.size.width, height: self.size.height * 0.11)
        let bottom = SKSpriteNode(color: UIColor(red: 255/255, green: 210/255, blue: 79/255, alpha: 1), size: bottomSize)
        bottom.name = "bottom"
        bottom.physicsBody = SKPhysicsBody(rectangleOf: bottomSize)
        bottom.physicsBody!.isDynamic = false
        bottom.zPosition = -1
        bottom.position = CGPoint(x: self.size.width/2, y: self.size.height * 0.055)
        addChild(bottom)
        
        let warningSize = CGSize(width: self.size.width, height: 5)
        
        warning = SKSpriteNode(color: UIColor(red: 1, green: 0, blue: 0, alpha: 1), size: warningSize)
        warning.zPosition = -1
        warning.position = CGPoint(x: self.size.width/2, y: self.size.height * warningHeight)
        warning.isHidden = true
        warning.name = "warning"
        addChild(warning)
        
        max = SKSpriteNode(color: UIColor(red: 1, green: 0, blue: 0, alpha: 1), size: warningSize)
        max.zPosition = -1
        max.position = CGPoint(x: self.size.width/2, y: self.size.height * maxHeight)
        max.isHidden = true
        max.name = "max"
        addChild(max)
        
        spawnTopCB(at: CGPoint(x: self.size.width/2, y: self.size.height * spawnHeight))
        
        muteButton = SKSpriteNode(texture: SKTexture(imageNamed: "unMuteMusic"))
        muteButton.name = "mute"
        muteButton.size = CGSize(width: 60, height: 60)
        muteButton.position = CGPoint(x: self.size.width * 0.87, y: self.size.height * 0.95)
        muteButton.zPosition = 2
        addChild(muteButton)
        
        // Background music
        if let musicLocation = Bundle.main.url(forResource: "menu sound", withExtension: ".mp3") {
            backgroundMusic = SKAudioNode(url: musicLocation)
            backgroundMusic.autoplayLooped = true
            addChild(backgroundMusic)
            backgroundMusic.run(SKAction.play())
            
            if muted {
                muteButton.texture = SKTexture(imageNamed: "muteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.0, duration: 0))
            } else {
                muteButton.texture = SKTexture(imageNamed: "unMuteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.42, duration: 0))
            }
        }
        
        // Sound Effects
        muteSoundEffectsButton = SKSpriteNode(imageNamed: "UnmuteButton")
        muteSoundEffectsButton.name = "muteSoundEffects"
        muteSoundEffectsButton.size = CGSize(width: 60, height: 60)
        muteSoundEffectsButton.position = CGPoint(x: self.size.width * 0.13, y: self.size.height * 0.85)
        muteSoundEffectsButton.zPosition = 2
        addChild(muteSoundEffectsButton)
        
        if let musicSoundEffectsLocation = Bundle.main.url(forResource: "sound effect #1", withExtension: ".aiff") {
            soundEffects = SKAudioNode(url: musicSoundEffectsLocation)
            soundEffects.autoplayLooped = false
            soundEffects.run(SKAction.changeVolume(to: Float(0.70), duration: 0))
            addChild(soundEffects)
        }
        // Other scenes pass `playSoundEffects` only; keep the mute flag aligned so we don’t force SFX on.
        mutedSoundEffects = !playSoundEffects
        muteSoundEffectsButton.texture = SKTexture(imageNamed: mutedSoundEffects ? "MuteButton" : "UnmuteButton")
        
        // Country Names
        nameButton = SKSpriteNode(texture: SKTexture(imageNamed: "names"))
        nameButton.name = "name"
        nameButton.size = CGSize(width: 60, height: 60)
        nameButton.position = CGPoint(x: self.size.width * 0.13, y: self.size.height * 0.95)
        nameButton.zPosition = 2
        addChild(nameButton)
        
        if showNames {
            nameButton.texture = SKTexture(imageNamed: "names")
        } else {
            nameButton.texture = SKTexture(imageNamed: "noNames")
        }
        
        resetButton = SKSpriteNode(imageNamed: "reset")
        resetButton.name = "reset"
        resetButton.size = CGSize(width: 68, height: 68)
        resetButton.position = CGPoint(x: self.size.width * 0.87, y: self.size.height * 0.85)
        resetButton.zPosition = 2
        addChild(resetButton)
        
        timerLabel = SKLabelNode(fontNamed: GameTypography.regularName)
        timerLabel.text = "Score: 0"
        timerLabel.horizontalAlignmentMode = .center
        timerLabel.position = CGPoint(x: self.size.width * 0.5, y: self.size.height * 0.923)
        self.timerLabel.fontSize = 20
        self.addChild(timerLabel)
        
        let tick = SKAction.run { [weak self] in
            guard let self, self.isActive else { return }
            self.counter += 1
        }
        run(.repeatForever(.sequence([tick, .wait(forDuration: 1)])))
        
//        if let vc = self.view?.window?.rootViewController {
//            let gameVC = vc as! GameViewController
//            gameVC.banner.backgroundColor = UIColor(red: 255/255, green: 210/255, blue: 79/255, alpha: 1)
//            gameVC.banner.isAutoloadEnabled = true
//            gameVC.banner.isHidden = false
//            
//        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isActive, !isPaused else { return }
        muteButton.isHidden = false
        muteSoundEffectsButton.isHidden = false
        nameButton.isHidden = false
        resetButton.isHidden = false
        
        if let touch = touches.first {
            let location = touch.location(in: self)
            let objects = nodes(at: location)
            // Touching Mute Button
            
            if objects.contains(muteButton) {
                muted = !muted
                
                if muted {
                    muteButton.texture = SKTexture(imageNamed: "muteMusic")
                    backgroundMusic.run(SKAction.changeVolume(to:0.0, duration: 0))
                } else {
                    muteButton.texture = SKTexture(imageNamed: "unMuteMusic")
                    backgroundMusic.run(SKAction.changeVolume(to:0.42, duration: 0))
                }
                return
            }
            
            
            // Touching Sound Effects Button
            if objects.contains(muteSoundEffectsButton) {
                mutedSoundEffects = !mutedSoundEffects
                
                if mutedSoundEffects {
                    muteSoundEffectsButton.texture = SKTexture(imageNamed: "MuteButton")
                    playSoundEffects = false
                } else {
                    muteSoundEffectsButton.texture = SKTexture(imageNamed: "UnmuteButton")
                    playSoundEffects = true
                }
                return
            }
            
            if objects.contains(nameButton) {
                showNames = !showNames
                
                if showNames {
                    nameButton.texture = SKTexture(imageNamed: "names")
                } else {
                    nameButton.texture = SKTexture(imageNamed: "noNames")
                }
                return
            }
            
            // Touching Reset Button
            //Reset button removes all balls, starts music back at the beginning, and carries over settings from previous game
            if objects.contains (resetButton) {
                guard let controller = view?.window?.rootViewController,
                      controller.presentedViewController == nil else { return }
                isPaused = true
                let ac = UIAlertController(title: "Reset Game", message: "Are you sure you want to reset your game?", preferredStyle: .alert)
                ac.addAction(UIAlertAction(title: "Yes", style: .default) { [weak self] _ in self?.resetGame() })
                ac.addAction(UIAlertAction(title: "No", style: .cancel) { [weak self] _ in self?.isPaused = false })
                ac.addAction(UIAlertAction(title: "Menu", style: .default) { [weak self] _ in self?.mainMenu() })
                controller.present(ac, animated: true)
                return
            }
        }
        
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isActive, !isPaused else { return }
        muteButton.isHidden = false
        muteSoundEffectsButton.isHidden = false
        nameButton.isHidden = false
        resetButton.isHidden = false
        
        if let touch = touches.first {
            let location = touch.location(in: self)
            let objects = nodes(at: location)
            
            if !objects.contains(muteButton)
                && !objects.contains(muteSoundEffectsButton)
                && !objects.contains(resetButton)
                && !objects.contains(nameButton) {
                for node in children {
                    if node.name == "ready" {
                        node.position = CGPoint(x: location.x, y: node.position.y)
                        if node.position.x < node.frame.size.width/2 {
                            node.position = CGPoint(x: node.frame.size.width/2, y: node.position.y)
                        }
                        
                        if node.position.x > (self.size.width - node.frame.size.width/2) {
                            node.position = CGPoint(x: (self.size.width - node.frame.size.width/2), y: node.position.y)
                        }
                        dropCB(node: node)
                    }
                }
            } else if objects.contains(muteSoundEffectsButton) {
                for node in children {
                    if node.name == "ready" && objects.contains(node){
                        node.position = CGPoint(x: location.x, y: node.position.y)
                        if node.position.x < node.frame.size.width/2 {
                            node.position = CGPoint(x: node.frame.size.width/2, y: node.position.y)
                        }
                        
                        if node.position.x > (self.size.width - node.frame.size.width/2) {
                            node.position = CGPoint(x: (self.size.width - node.frame.size.width/2), y: node.position.y)
                        }
                        dropCB(node: node)
                    }
                }
            } else if objects.contains(resetButton) {
                for node in children {
                    if node.name == "ready" && objects.contains(node) {
                        node.position = CGPoint(x: location.x, y: node.position.y)
                        if node.position.x < node.frame.size.width/2 {
                            node.position = CGPoint(x: node.frame.size.width/2, y: node.position.y)
                        }
                        
                        if node.position.x > (self.size.width - node.frame.size.width/2) {
                            node.position = CGPoint(x: (self.size.width - node.frame.size.width/2), y: node.position.y)
                        }
                        dropCB(node: node)
                    }
                }
            }
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isActive, !isPaused else { return }
        
        if let touch = touches.first {
            let location = touch.location(in: self)
            let objects = nodes(at: location)
            
            for node in children {
                if node.name == "ready" {
                    if !objects.contains(muteButton)
                        && !objects.contains(muteSoundEffectsButton)
                        && !objects.contains(resetButton)
                        && !objects.contains(nameButton){
                        muteButton.isHidden = true
                        muteSoundEffectsButton.isHidden = true
                        nameButton.isHidden = true
                        resetButton.isHidden = true
                        
                        if let cb = getCountryball(node: node) {
                            node.position = CGPoint(x: location.x, y: node.position.y)
                            if node.position.x < node.frame.size.width/2 {
                                node.position = CGPoint(x: node.frame.size.width/2, y: node.position.y)
                            }
                            
                            if node.position.x > (self.size.width - node.frame.size.width/2) {
                                node.position = CGPoint(x: (self.size.width - node.frame.size.width/2), y: node.position.y)
                            }
                            return
                        }
                    }
                }
            }
        }
    }
    
    func didBegin(_ contact: SKPhysicsContact) {
        guard isActive, !isPaused else { return }
        //MARK: Collisions
        if contact.bodyA.node?.name == "ball" && (contact.bodyB.node?.name == "bottom" || contact.bodyB.node?.name == "ball") {
            
            if let cb = getCountryball(node: contact.bodyA.node!) {
                cb.dropped = true
                
                if showNames && !cb.nameShown {
                    showName(cb: cb)
                }
                
                cb.nameShown = true
                
                if playSoundEffects && !cb.hapticsActivated {
                    feedbackGen.notificationOccurred(.success)
                    cb.hapticsActivated = true
                }
                
                
                if contact.bodyB.node?.name == "ball" {
                    if let cb1 = getCountryball(node: contact.bodyB.node!) {
                        
                        cb1.dropped = true
                        //cb1.hapticsActivated = true
                        
                        if showNames && !cb1.nameShown {
                            showName(cb: cb1)
                        }
                        
                        if playSoundEffects && !cb1.hapticsActivated {
                            feedbackGen.notificationOccurred(.success)
                            cb1.hapticsActivated = true
                        }
                        
                        cb1.nameShown = true
                        collisionBetween(cb: cb, object: contact.bodyB.node!)
                    }
                } else {
                    if let ballNode = cb.ballNode {
                        let velocity = CGVector(dx: ballNode.physicsBody!.mass * 1.5 * CGFloat(leftOrRight()), dy: ballNode.physicsBody!.mass * 1.5)
                        ballNode.run(SKAction.applyForce(velocity, duration: 1))
                    }
                }
            }
        } else if (contact.bodyA.node?.name == "bottom" || contact.bodyA.node?.name == "ball") && contact.bodyB.node?.name == "ball" {
            if let cb = getCountryball(node: contact.bodyB.node! as! SKSpriteNode) {
                cb.dropped = true
                
                if showNames && !cb.nameShown {
                    showName(cb: cb)
                }
                
                cb.nameShown = true
                
                if playSoundEffects && !cb.hapticsActivated {
                    feedbackGen.notificationOccurred(.success)
                    cb.hapticsActivated = true
                }
                
                if contact.bodyA.node?.name == "ball" {
                    if let cb1 = getCountryball(node: contact.bodyA.node!) {
                        cb1.dropped = true
                        if playSoundEffects && !cb1.hapticsActivated {
                            feedbackGen.notificationOccurred(.success)
                            cb1.hapticsActivated = true
                        }
                        
                        if showNames && !cb1.nameShown {
                            showName(cb: cb1)
                        }
                        
                        cb1.nameShown = true
                        collisionBetween(cb: cb, object: contact.bodyA.node!)
                    }
                } else {
                    if let ballNode = cb.ballNode {
                        let velocity = CGVector(dx: ballNode.physicsBody!.mass * 1.5 * CGFloat(leftOrRight()), dy: ballNode.physicsBody!.mass * 1.5)
                        ballNode.run(SKAction.applyForce(velocity, duration: 1))
                    }
                }
            }
        }
        
    }
    
    override func update(_ currentTime: TimeInterval) {
        guard isActive, !isPaused else { return }
        // Cap the frame interval so a pause cannot trigger a loss by itself.
        let elapsed = min(currentTime - (previousUpdateTime ?? currentTime), 0.05)
        previousUpdateTime = currentTime
        var hasOverflow = false
        var hasSettledWorld = false

        for ball in balls {
            guard let node = ball.ballNode, node.name == "ball", let body = node.physicsBody else { continue }
            let isOverLimit = node.position.y + ball.ballSize / 2 >= max.position.y - 2.5
            if !isOverLimit {
                ball.dropped = true
            }
            guard ball.dropped else { continue }

            if node.position.y >= warning.position.y && body.velocity.dy >= 0 {
                max.isHidden = false
            }

            hasOverflow = hasOverflow || isOverLimit
            guard isOverLimit || (prizeReady && ball.ballName == "world"),
                  body.isResting || !body.allContactedBodies().isEmpty else {
                ball.settling = nil
                continue
            }

            if let settling = ball.settling, settling.isOverLimit == isOverLimit,
               hypot(node.position.x - settling.position.x, node.position.y - settling.position.y) <= Self.settlingDistance {
                ball.settling?.time += elapsed
            } else {
                ball.settling = (node.position, 0, isOverLimit)
            }

            guard let settling = ball.settling, settling.time >= Self.settlingDuration else { continue }
            if isOverLimit {
                showLoss()
                return
            }
            hasSettledWorld = true
        }

        if hasSettledWorld && !hasOverflow {
            showPrize()
        }
    }

    func collisionBetween(cb: Countryball?, object: SKNode?) {
        
        if let ballNode  = cb?.ballNode  {
            if object?.name == "ball" && ballNode.name == "ball" {
                if let cb2 = getCountryball(node: object!) {
                    
                    if (cb!.ballName == cb2.ballName && cb2.ballName != "world") {
                        if let node1 = cb!.ballNode {
                            if let node2 = cb2.ballNode {
                                let newX = (node1.position.x + node2.position.x)/2.0
                                let newY = (node1.position.y + node2.position.y)/2.0
                                
                                
                                destroyBall(ball: cb!)
                                destroyBall(ball: cb2)
                                
                                let ballName = cb2.ballName
                                let position = CGPoint(x: newX, y: newY)
                                run(after: 0.05) { [weak self] in
                                    self?.combineBall(named: ballName, at: position)
                                }
                            }
                        }
                        
                        //Play sound effect
                        if playSoundEffects {
                            soundEffects.run(SKAction.play())
                        }
                        
                        
                        if showNames && !cb2.nameShown {
                            showName(cb: cb2)
                            cb2.nameShown = true
                        }
                        
                    }
                }
            }
        }
    }
    
    private func combineBall(named ballName: String, at position: CGPoint) {
        guard isActive, let index = names.firstIndex(of: ballName), index + 1 < names.count else { return }

        let newName = names[index + 1]
        let newBall = Countryball()
        newBall.spawn(at: position, named: newName)
        let ballNode = newBall.ballNode!
        ballNode.physicsBody!.isDynamic = true
        ballNode.name = "ball"
        addChild(ballNode)
        balls.append(newBall)

        let mass = ballNode.physicsBody!.mass
        let velocity = CGVector(dx: mass * 1.5 * CGFloat(leftOrRight()), dy: mass * 1.5)
        ballNode.run(.applyForce(velocity, duration: 1))

        if showNames {
            showName(cb: newBall)
            newBall.nameShown = true
        }
        if playSoundEffects {
            feedbackGen.notificationOccurred(.success)
            newBall.hapticsActivated = true
        }

        if let fireParticles = SKEmitterNode(fileNamed: "Spark") {
            fireParticles.position = ballNode.position
            fireParticles.name = "fireParticles"
            addChild(fireParticles)
            fireParticles.run(.sequence([.wait(forDuration: 0.5), .removeFromParent()]))
        }

        newBall.dropped = true
        if newName == "world" {
            run(after: 2.0) { [weak self] in self?.prizeReady = true }
        }
    }

    private func showPrize() {
        guard let view else { return }
        let carousel = PrizeCarouselScene(size: view.bounds.size)
        carousel.scaleMode = .resizeFill
        carousel.muted = muted
        carousel.showNames = showNames
        carousel.playSoundEffects = playSoundEffects
        leave(for: carousel, transition: .crossFade(withDuration: 0.6))
    }

    private func showLoss() {
        let scene = SKScene(fileNamed: "EndScene") as! EndScene
        scene.muted = muted
        scene.showNames = showNames
        scene.playSoundEffects = playSoundEffects
        leave(for: scene, transition: .crossFade(withDuration: 1))
    }

    func showName(cb: Countryball) {
        var cbName = ""
        
        if cb.ballName == "uk" {
            cbName = "UK"
        } else if cb.ballName == "vatican"{
            cbName = "Vatican City"
        } else {
            cbName = cb.ballName.capitalized
        }
        
        let name = SKLabelNode(fontNamed: GameTypography.regularName)
        name.text = cbName
        
        if let ballNode = cb.ballNode {
            if ballNode.position.x < name.frame.size.width/2 {
                name.position = CGPoint(x: name.frame.size.width/2, y: ballNode.position.y + cb.ballSize*1.05)
            } else if ballNode.position.x > self.size.width - name.frame.size.width/2 {
                name.position = CGPoint(x: self.size.width - name.frame.size.width/2, y: ballNode.position.y + cb.ballSize*1.05)
            } else {
                name.position = CGPoint(x: ballNode.position.x, y: ballNode.position.y + cb.ballSize*1.05)
            }
        }
        name.zPosition = 5
        addChild(name)
        
        name.run(.sequence([.wait(forDuration: 0.2), .removeFromParent()]))
    }

    func destroyBall(ball: Countryball) {
        //Remove countryballs from array
        for (index, ball1) in balls.enumerated() {
            if let ballNode = ball.ballNode {
                if let ballNode1 = ball1.ballNode {
                    if ballNode.position == ballNode1.position {
                        balls.remove(at: index)
                    }
                }
            }
        }
        
        if let ballNode = ball.ballNode {
            ballNode.removeFromParent()
            
            // Remove actions
            ballNode.removeAllActions()
            
            // Disable physics
            ballNode.physicsBody?.isDynamic = false
            ballNode.physicsBody = nil
            
            // Release textures
            ballNode.texture = nil
        }
        
    }
    
    func spawnTopCB(at position: CGPoint) {
        let ball = Countryball()
        ball.spawn(at: position, named: ball.newCbName())
        ball.ballNode!.name = "ready"
        addChild(ball.ballNode!)
        balls.append(ball)
    }
    
    func dropCB(node: SKNode) {
        
        node.physicsBody!.isDynamic = true
        node.physicsBody!.restitution = 0.005
        node.name = "ball"
        
        run(after: 0.75) { [weak self] in
            guard let self, self.isActive else { return }
            self.spawnTopCB(at: CGPoint(x: self.size.width * 0.5, y: self.size.height * self.spawnHeight))
        }
    }

    func leftOrRight() -> Int {
        let right = Bool.random()
        var direction = 0
        
        if !right {
            direction = -1
        } else {
            direction = 1
        }
        
        return direction
    }
    
    func getCountryball(node: SKNode) -> Countryball? {
        for ball in balls {
            if let ballNode = ball.ballNode {
                if node.position == ballNode.position {
                    return ball
                }
            }
        }
        return nil
    }
    
    private func resetGame() {
        guard isActive else { return }
        let scene = SKScene(fileNamed: "GameScene") as! GameScene
        scene.muted = muted
        scene.showNames = showNames
        scene.playSoundEffects = playSoundEffects
        leave(for: scene)
    }

    private func mainMenu() {
        guard isActive else { return }
        let scene = SKScene(fileNamed: "WelcomeScene") as! WelcomeScene
        scene.muted = muted
        scene.showNames = showNames
        scene.playSoundEffects = playSoundEffects
        leave(for: scene, transition: .crossFade(withDuration: 1))
    }
}
