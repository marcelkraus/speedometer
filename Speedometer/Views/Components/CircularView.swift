import UIKit

class CircularView: UIView {
    /// A round cap draws a dot even for an empty arc, so the indicator hides below this fillment.
    private static let hiddenFillment = 0.003

    private static let endAngle = CGFloat.pi * 1.5

    private static let lightTintShare = 0.55

    private static let lineWidth = 17.0

    private static let longTickInterval = 3

    private static let longTickLength = 12.0

    private static let shortTickLength = 7.0

    private static let startAngle = CGFloat.pi

    private static let tickCount = 6

    private static let tickGap = 6.0

    private static let tickLineWidth = 2.0

    private let indicatorColor: UIColor

    private let trackColor: UIColor

    private let gradientLayer = CAGradientLayer()

    private let indicatorLayer = CAShapeLayer()

    private let tickLayer = CAShapeLayer()

    private let trackLayer = CAShapeLayer()

    init(indicatorColor: UIColor, trackColor: UIColor) {
        self.indicatorColor = indicatorColor
        self.trackColor = trackColor

        super.init(frame: .zero)

        for shapeLayer in [indicatorLayer, tickLayer, trackLayer] {
            shapeLayer.fillColor = UIColor.clear.cgColor
            shapeLayer.lineCap = .round
        }
        indicatorLayer.lineWidth = Self.lineWidth
        indicatorLayer.strokeColor = UIColor.black.cgColor
        tickLayer.lineWidth = Self.tickLineWidth
        trackLayer.lineWidth = Self.lineWidth
        gradientLayer.mask = indicatorLayer

        layer.addSublayer(trackLayer)
        layer.addSublayer(tickLayer)
        layer.addSublayer(gradientLayer)

        registerForTraitChanges([UITraitAccessibilityContrast.self, UITraitUserInterfaceStyle.self]) { (self: Self, _: UITraitCollection) in
            self.showColors()
        }
        showIndicatorFillment()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var indicatorFillment = 0.0 {
        didSet {
            showIndicatorFillment()
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        showColors()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let arc = Arc(center: CGPoint(x: bounds.maxX, y: bounds.maxY), radius: bounds.width - Self.lineWidth / 2.0)
        // The round caps reach past the bounds, so the gradient and its mask get room around them.
        let gradientFrame = bounds.insetBy(dx: -Self.lineWidth, dy: -Self.lineWidth)
        let indicatorArc = Arc(center: CGPoint(x: arc.center.x - gradientFrame.minX, y: arc.center.y - gradientFrame.minY), radius: arc.radius)

        withoutActions {
            trackLayer.path = arc.path.cgPath
            tickLayer.path = tickPath(along: arc).cgPath
            gradientLayer.frame = gradientFrame
            gradientLayer.startPoint = unitPoint(indicatorArc.start, in: gradientFrame.size)
            gradientLayer.endPoint = unitPoint(indicatorArc.end, in: gradientFrame.size)
            indicatorLayer.frame = gradientLayer.bounds
            indicatorLayer.path = indicatorArc.path.cgPath
        }
    }
}

// MARK: - Arc

private extension CircularView {
    struct Arc {
        let center: CGPoint
        let radius: CGFloat

        var start: CGPoint {
            point(at: CircularView.startAngle, radius: radius)
        }

        var end: CGPoint {
            point(at: CircularView.endAngle, radius: radius)
        }

        var path: UIBezierPath {
            UIBezierPath(arcCenter: center, radius: radius, startAngle: CircularView.startAngle, endAngle: CircularView.endAngle, clockwise: true)
        }

        func point(at angle: CGFloat, radius: CGFloat) -> CGPoint {
            CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
        }
    }
}

// MARK: - Private Methods

private extension CircularView {
    func tickPath(along arc: Arc) -> UIBezierPath {
        let path = UIBezierPath()
        let outerRadius = arc.radius - Self.lineWidth / 2.0 - Self.tickGap

        for tick in 0 ... Self.tickCount {
            let angle = Self.startAngle + (Self.endAngle - Self.startAngle) * CGFloat(tick) / CGFloat(Self.tickCount)
            let innerRadius = outerRadius - (tick % Self.longTickInterval == 0 ? Self.longTickLength : Self.shortTickLength)
            path.move(to: arc.point(at: angle, radius: outerRadius))
            path.addLine(to: arc.point(at: angle, radius: innerRadius))
        }

        return path
    }

    func unitPoint(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: point.x / size.width, y: point.y / size.height)
    }

    func showColors() {
        let indicatorColor = indicatorColor.resolvedColor(with: traitCollection)
        let trackColor = trackColor.resolvedColor(with: traitCollection).cgColor

        withoutActions {
            trackLayer.strokeColor = trackColor
            tickLayer.strokeColor = trackColor
            gradientLayer.colors = [lightTint(of: indicatorColor).cgColor, indicatorColor.cgColor]
        }
    }

    func showIndicatorFillment() {
        withoutActions {
            gradientLayer.isHidden = indicatorFillment < Self.hiddenFillment
            indicatorLayer.strokeEnd = CGFloat(indicatorFillment)
        }
    }

    func lightTint(of color: UIColor) -> UIColor {
        var red: CGFloat = 0.0
        var green: CGFloat = 0.0
        var blue: CGFloat = 0.0
        var alpha: CGFloat = 0.0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return color
        }

        let tint = { (component: CGFloat) in component + (1.0 - component) * Self.lightTintShare }

        return UIColor(red: tint(red), green: tint(green), blue: tint(blue), alpha: alpha)
    }

    func withoutActions(_ changes: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        changes()
        CATransaction.commit()
    }
}
