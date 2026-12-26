import UIKit

enum GameTypography {
    static let regularName = "AmericanTypewriter"

    static func font(ofSize size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        let name: String
        switch weight {
        case .semibold: name = "AmericanTypewriter-Semibold"
        case .bold: name = "AmericanTypewriter-Bold"
        default: name = regularName
        }
        return UIFont(name: name, size: size) ?? .systemFont(ofSize: size, weight: weight)
    }

    static func apply(to navigationBar: UINavigationBar) {
        navigationBar.titleTextAttributes = [.font: font(ofSize: 17, weight: .semibold)]
        navigationBar.largeTitleTextAttributes = [.font: font(ofSize: 34, weight: .bold)]
    }
}
