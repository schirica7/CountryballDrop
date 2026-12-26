//
//  GameViewController.swift
//  CountryballDrop
//
//  Created by Stefan Chirica on 3/14/23.
//

import GoogleMobileAds
import UserMessagingPlatform
import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {
    var isMobileAdsStartCalled = false
    private var collectionMenuSettings: (muted: Bool, showNames: Bool, playSoundEffects: Bool)?
    
//    let banner: GADBannerView = {
//        let banner = GADBannerView()
//        
//        //Test ads
//        //banner.adUnitID = "ca-app-pub-3940256099942544/2934735716"
//        
//        //Real ads
//        //banner.adUnitID = "ca-app-pub-6080953864782497/4087148077"
//        //banner.load(GADRequest())
//        return banner
//    }()
    

    override func viewDidLoad() {
        super.viewDidLoad()
//        banner.backgroundColor = UIColor(red: 158/255, green: 217/255, blue: 218/255, alpha: 1)
//        banner.rootViewController = self
//        view.addSubview(banner)
//        banner.isHidden = true
        
        if let view = self.view as! SKView? {
            // Load the SKScene from 'GameScene.sks'
            if let scene = SKScene(fileNamed: "WelcomeScene") {
                // Set the scale mode to scale to fit the window
                scene.scaleMode = .resizeFill
                
                // Present the scene
                view.presentScene(scene)
            }
            
            view.ignoresSiblingOrder = true
            
            view.showsFPS = false
            view.showsNodeCount = false
        }
        
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        //banner.frame = CGRect(x: view.frame.size.width * 0.1, y: view.frame.size.height * 0.9175, width: view.frame.size.width * 0.8, height: view.frame.size.height * 0.055)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let settings = collectionMenuSettings,
              let view = view as? SKView,
              let menu = SKScene(fileNamed: "WelcomeScene") as? WelcomeScene else { return }

        collectionMenuSettings = nil
        menu.scaleMode = .resizeFill
        menu.muted = settings.muted
        menu.showNames = settings.showNames
        menu.playSoundEffects = settings.playSoundEffects
        view.presentScene(menu)
    }

    func presentCountryballCollection() {
        guard presentedViewController == nil,
              let menu = (view as? SKView)?.scene as? WelcomeScene,
              menu.isActive else { return }

        collectionMenuSettings = (menu.muted, menu.showNames, menu.playSoundEffects)
        menu.leave(for: nil)
        //banner.isHidden = true

        let collection = CountryballCollectionViewController()
        let nav = UINavigationController(rootViewController: collection)
        nav.modalPresentationStyle = .fullScreen
        nav.navigationBar.prefersLargeTitles = true
        GameTypography.apply(to: nav.navigationBar)
        present(nav, animated: true)
    }
}
