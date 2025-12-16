//
//  UIColor+Extension.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import UIKit
// import Lottie // Uncomment when Lottie is added to project

extension UIColor {
    // TODO: Uncomment when Lottie is added to project
    /*
    var lottieColorValue: LottieColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        // Используем более надежный метод получения компонентов цвета
        if let components = cgColor.components, components.count >= 3 {
            red = components[0]
            green = components.count >= 2 ? components[1] : 0
            blue = components.count >= 3 ? components[2] : 0
            alpha = components.count >= 4 ? components[3] : 1.0
        } else {
            // Fallback для цветов без RGB компонентов
            getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        }
        
        return LottieColor(r: Double(red), g: Double(green), b: Double(blue), a: Double(alpha))
    }
    */
}

