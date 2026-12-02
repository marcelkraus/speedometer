import CoreText
import UIKit

enum Theme: String, CaseIterable {
    case pear, blueberry, orange, raspberry

    static var selected: Self {
        // Return default theme in case the selected theme id is not set yet.
        guard let themeIdentifier = UserDefaults.standard.string(forKey: Key.selectedTheme) else {
            return .default
        }
        // Return default theme in case the selected theme can not be used to
        // create an `Theme`, e.g. when a `Theme` was removed.
        guard let theme = Theme(rawValue: themeIdentifier) else {
            return .default
        }

        return theme
    }

    var name: String {
        "Theme.\(rawValue.capitalized).Name".localized
    }

    var isSelected: Bool {
        self == AppDelegate.shared.theme
    }

    private static var `default`: Self {
        .pear
    }
}

// MARK: - Colors

extension Theme {
    var backgroundColor: UIColor {
        .secondarySystemBackground
    }

    var primaryContentColor: UIColor {
        .label
    }

    var secondaryContentColor: UIColor {
        .secondaryLabel
    }

    var tertiaryContentColor: UIColor {
        .tertiaryLabel
    }

    var interactionColor: UIColor {
        UIColor(named: "\(rawValue.capitalized).Corporate")!
    }

    var onInteractionColor: UIColor {
        .white
    }
}

// MARK: - Fonts

extension Theme {
    private static let speedFontSize = 92.0

    var activityIndicatorFont: UIFont {
        .preferredFont(forTextStyle: .caption2)
    }

    var buttonFont: UIFont {
        .preferredFont(forTextStyle: .callout)
    }

    var disclaimerFont: UIFont {
        .preferredFont(forTextStyle: .caption1)
    }

    var headingFont: UIFont {
        .preferredFont(forTextStyle: .title1)
    }

    var locationFont: UIFont {
        .preferredFont(forTextStyle: .body)
    }

    var speedFont: UIFont {
        let font = UIFont.systemFont(ofSize: Self.speedFontSize, weight: .thin)
        let monospacedDigits: [UIFontDescriptor.FeatureKey: Int] = [.type: kNumberSpacingType, .selector: kMonospacedNumbersSelector]
        guard let descriptor = font.fontDescriptor.withDesign(.rounded)?.addingAttributes([.featureSettings: [monospacedDigits]]) else {
            return font
        }

        return UIFont(descriptor: descriptor, size: Self.speedFontSize)
    }

    var swipeInfoFont: UIFont {
        .preferredFont(forTextStyle: .caption2)
    }

    var textFont: UIFont {
        .preferredFont(forTextStyle: .subheadline)
    }

    var unitFont: UIFont {
        .preferredFont(forTextStyle: .title2)
    }
}
