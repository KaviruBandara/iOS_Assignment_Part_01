/*
QuizMate - App Colors
Modern Dark Gradient Theme

Abstract:
Dark navy to teal gradient with neon green accents
*/

import Foundation
import SwiftUI

extension Color {
    // MARK: - Primary Background Colors (Dark Gradient)
    static var appDarkNavy: Color {
        return Color(red: 0.11, green: 0.15, blue: 0.25)
    }
    
    static var appDarkTeal: Color {
        return Color(red: 0.15, green: 0.25, blue: 0.30)
    }
    
    static var appMidTeal: Color {
        return Color(red: 0.20, green: 0.35, blue: 0.40)
    }
    
    // MARK: - Accent Colors (Neon Green)
    static var appNeonGreen: Color {
        return Color(red: 0.73, green: 0.98, blue: 0.40)
    }
    
    static var appLimeGreen: Color {
        return Color(red: 0.60, green: 0.95, blue: 0.35)
    }
    
    static var appDarkGreen: Color {
        return Color(red: 0.40, green: 0.70, blue: 0.30)
    }
    
    // MARK: - Card/Surface Colors (Semi-transparent overlays)
    static var appCardDark: Color {
        return Color(red: 0.15, green: 0.20, blue: 0.30).opacity(0.6)
    }
    
    static var appCardLight: Color {
        return Color(red: 0.20, green: 0.25, blue: 0.35).opacity(0.4)
    }
    
    static var appGlassmorphism: Color {
        return Color.white.opacity(0.1)
    }
    
    // MARK: - Text Colors
    static var appTextPrimary: Color {
        return Color.white
    }
    
    static var appTextSecondary: Color {
        return Color.white.opacity(0.7)
    }
    
    static var appTextTertiary: Color {
        return Color.white.opacity(0.5)
    }
    
    // MARK: - Semantic Colors
    static var appSuccess: Color {
        return Color(red: 0.40, green: 0.85, blue: 0.55)
    }
    
    static var appWarning: Color {
        return Color(red: 1.0, green: 0.75, blue: 0.30)
    }
    
    static var appError: Color {
        return Color(red: 0.95, green: 0.40, blue: 0.40)
    }
    
    static var appInfo: Color {
        return Color(red: 0.40, green: 0.75, blue: 0.95)
    }
}
