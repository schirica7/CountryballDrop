import SpriteKit

class GameScreen: SKScene {
    private var hasEnded = false

    final var isActive: Bool {
        !hasEnded && view?.scene === self
    }

    final func leave(for nextScene: SKScene?, transition: SKTransition? = nil) {
        guard isActive, let view else { return }
        endScreen()

        if let nextScene, let transition {
            view.presentScene(nextScene, transition: transition)
        } else {
            view.presentScene(nextScene)
        }
    }

    final override func willMove(from view: SKView) {
        endScreen()
        super.willMove(from: view)
    }

    final func run(after delay: TimeInterval, _ action: @escaping () -> Void) {
        run(.sequence([.wait(forDuration: delay), .run(action)]))
    }

    private func endScreen() {
        guard !hasEnded else { return }
        hasEnded = true
        isUserInteractionEnabled = false
        physicsWorld.contactDelegate = nil
        stopActionsAndAudio(in: self)
    }

    private func stopActionsAndAudio(in node: SKNode) {
        node.removeAllActions()
        for child in node.children {
            stopActionsAndAudio(in: child)
        }
        // SpriteKit keeps the visual nodes for the outgoing transition.
        if node is SKAudioNode {
            node.removeFromParent()
        }
    }
}
