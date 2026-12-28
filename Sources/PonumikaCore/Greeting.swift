import Foundation

/// The one-line title on Today. Same breakpoints as the prototype's `rcGreet`.
public enum Greeting {
    public static func text(hour: Int) -> String {
        switch hour {
        case ..<5: return "Still up?"
        case 5..<12: return "Good morning."
        case 12..<17: return "Good afternoon."
        case 17..<21: return "Good evening."
        default: return "Good night."
        }
    }
}
