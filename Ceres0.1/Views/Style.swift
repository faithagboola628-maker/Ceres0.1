import SwiftUI

struct AppColors {
    
    static let primary = Color(.orange)
    static let background = Color(.gray)
    static let secondaryBackground = Color(.green)
    static let text = Color.black
    static let secondaryText = Color(red:250/255, green:128/255, blue: 114/255)
    static let titleText = Color(.yellow)
    static let error = Color.red
    static let warning = Color.orange
    // Add more custom colors as needed
}

struct AppFonts {
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let title = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let headline = Font.system(size: 20, weight: .semibold, design: .default)
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    // Add more font styles as needed
}

struct AppSpacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
    static let extraLarge: CGFloat = 32
}
