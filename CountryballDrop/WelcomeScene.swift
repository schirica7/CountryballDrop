//
//  WelcomeScene.swift
//  CountryballDrop
//
//  Created by Benjamin Hsiao on 4/14/23.
//
import UIKit
import SpriteKit

class WelcomeScene: GameScreen {

    private static let startGameActionKey = "startGame"
    private let buttonPress = SKAction.sequence([.scale(to: 0.96, duration: 0.07), .scale(to: 1, duration: 0.13)])
    
    private var playButton = SKShapeNode()
    private let collectionButton = SKNode()
    var backgroundMusic = SKAudioNode()
    var muteButton = SKSpriteNode()
    var nameButton = SKSpriteNode()
    var muted = false {
        didSet {
            if muted {
                muteButton.texture = SKTexture(imageNamed: "muteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.0, duration: 0))
            } else {
                muteButton.texture = SKTexture(imageNamed: "unMuteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.42, duration: 0))
            }
        }
    }
    var showNames = true {
        didSet {
            if showNames {
                nameButton.texture = SKTexture(imageNamed: "names")
            } else {
                nameButton.texture = SKTexture(imageNamed: "noNames")
            }
        }
    }
    var playSoundEffects = true

    /// Bounds of the Collection control in scene coordinates (parent `SKNode` is not hit-tested; shape hit areas can be inconsistent).
    private var collectionButtonHitFrame = CGRect.null
   
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 158/255, green: 217/255, blue: 218/255, alpha: 1)
        let titleButton = SKSpriteNode(imageNamed: "title")
        titleButton.name = "Title"
        titleButton.zPosition = 2
        titleButton.position = CGPoint(x: self.size.width * 0.5, y: self.size.height * 0.65)
        addChild(titleButton)

        let playSize = CGSize(width: 200, height: 60)
        let playCornerRadius: CGFloat = 16
        let playBorder = UIColor(red: 145/255, green: 23/255, blue: 36/255, alpha: 1)
        playButton = SKShapeNode(rectOf: playSize, cornerRadius: playCornerRadius)
        playButton.name = "Play"
        playButton.fillColor = UIColor(red: 200/255, green: 16/255, blue: 46/255, alpha: 1)
        playButton.strokeColor = playBorder
        playButton.lineWidth = 2
        playButton.zPosition = 2
        playButton.position = CGPoint(x: self.size.width * 0.5, y: self.size.height * 0.5)

        let playFont = GameTypography.font(ofSize: 28, weight: .bold)
        let playLabel = SKLabelNode(fontNamed: playFont.fontName)
        playLabel.text = "Play!"
        playLabel.fontSize = playFont.pointSize
        playLabel.fontColor = .white
        playLabel.verticalAlignmentMode = .center
        playLabel.zPosition = 1
        playButton.addChild(playLabel)
        addChild(playButton)
        
        muteButton = SKSpriteNode(texture: SKTexture(imageNamed: "unMuteMusic"))
        muteButton.position = CGPoint(x: self.size.width * 0.35, y: self.size.height * 0.35)
        muteButton.zPosition = 2
        addChild(muteButton)
        
        nameButton = SKSpriteNode(texture: SKTexture(imageNamed: "names"))
        nameButton.position = CGPoint(x: self.size.width * 0.65, y: self.size.height * 0.35)
        nameButton.zPosition = 2
        addChild(nameButton)
        if showNames {
            nameButton.texture = SKTexture(imageNamed: "names")
        } else {
            nameButton.texture = SKTexture(imageNamed: "noNames")
        }

        collectionButton.zPosition = 2
        collectionButton.position = CGPoint(x: self.size.width * 0.5, y: self.size.height * 0.22)
        let btnW = min(self.size.width * 0.58, 280)
        let btnH: CGFloat = 50
        let collectionFrame = SKShapeNode(rectOf: CGSize(width: btnW, height: btnH), cornerRadius: 14)
        collectionFrame.strokeColor = UIColor(red: 200/255, green: 16/255, blue: 46/255, alpha: 1)
        collectionFrame.lineWidth = 4
        collectionFrame.fillColor = SKColor.white.withAlphaComponent(0.22)
        // Drawable children participate in `nodes(at:)`; parent SKNode does not.
        collectionFrame.name = "Collection"
        collectionButton.addChild(collectionFrame)
        let collectionLabel = SKLabelNode(fontNamed: GameTypography.regularName)
        collectionLabel.text = "Collection"
        collectionLabel.fontSize = 22
        collectionLabel.fontColor = UIColor.darkGray
        collectionLabel.verticalAlignmentMode = .center
        collectionLabel.horizontalAlignmentMode = .center
        collectionLabel.zPosition = 1
        collectionLabel.name = "Collection"
        collectionButton.addChild(collectionLabel)
        addChild(collectionButton)

        let c = collectionButton.position
        collectionButtonHitFrame = CGRect(x: c.x - btnW / 2, y: c.y - btnH / 2, width: btnW, height: btnH)

        
        if let musicLocation = Bundle.main.url(forResource: "menu sound", withExtension: ".mp3") {
            backgroundMusic = SKAudioNode(url: musicLocation)
            backgroundMusic.autoplayLooped = true
            addChild(backgroundMusic)
            backgroundMusic.run(SKAction.changeVolume(to: Float(0.42), duration: 0))
            backgroundMusic.run(SKAction.play())
            
            if muted {
                muteButton.texture = SKTexture(imageNamed: "muteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.0, duration: 0))
            } else {
                muteButton.texture = SKTexture(imageNamed: "unMuteMusic")
                backgroundMusic.run(SKAction.changeVolume(to:0.42, duration: 0))
            }
        }
        
        if let vc = self.view?.window?.rootViewController {
            let gameVC = vc as! GameViewController
//            gameVC.banner.isAutoloadEnabled = true
//            gameVC.banner.isHidden = false
        }
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isActive, !collectionButton.hasActions() else { return }
        if let touch = touches.first {
            let location = touch.location(in: self)
            let objects = nodes(at: location)
            
            if playButton.frame.contains(location) && action(forKey: Self.startGameActionKey) == nil {
                playButton.run(buttonPress)
                let startGame = SKAction.run { [weak self] in
                    guard let self, self.isActive else { return }
                    let scene = SKScene(fileNamed: "GameScene") as! GameScene
                    scene.muted = self.muted
                    scene.showNames = self.showNames
                    scene.playSoundEffects = self.playSoundEffects
                    
                    let transition = SKTransition.crossFade(withDuration: 2)
                    self.leave(for: scene, transition: transition)
                }
                run(.sequence([.wait(forDuration: 1), startGame]), withKey: Self.startGameActionKey)
                return
            }
            
            if objects.contains (muteButton) {
                muted = !muted
                return
            }
            
            if objects.contains (nameButton) {
                showNames = !showNames
                return
            }

            let hitCollectionNode = objects.contains(where: { $0.name == "Collection" })
            let hitCollectionRect = collectionButtonHitFrame.contains(location)
            if hitCollectionNode || hitCollectionRect {
                guard let controller = view?.window?.rootViewController as? GameViewController else { return }
                removeAction(forKey: Self.startGameActionKey)
                collectionButton.run(buttonPress) { [weak self, weak controller] in
                    guard self?.isActive == true else { return }
                    controller?.presentCountryballCollection()
                }
                return
            }
        }
    }
}

