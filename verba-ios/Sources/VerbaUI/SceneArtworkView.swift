#if canImport(SwiftUI)
import SwiftUI
import VerbaCore
import VerbaCurriculum

/// Semantic vector scene illustration for zero-translation immersion cards and roleplay backdrops.
/// Renders expressive color-coded iconography and visual grammatical cues (plurality, motion vs. static,
/// polarity, and timeline cues) when bundled AVIF photography is not yet downloaded.
public struct SceneArtworkView: View {
    public let conceptKey: String
    public let contrastValue: String
    public let dominantColors: [String]
    public let compact: Bool

    public init(
        conceptKey: String,
        contrastValue: String = "",
        dominantColors: [String] = [],
        compact: Bool = false
    ) {
        self.conceptKey = conceptKey
        self.contrastValue = contrastValue
        self.dominantColors = dominantColors
        self.compact = compact
    }

    public var body: some View {
        let spec = Self.visualSpec(for: conceptKey, contrastValue: contrastValue, dominantColors: dominantColors)

        ZStack {
            LinearGradient(
                colors: [spec.primaryColor.opacity(0.24), spec.secondaryColor.opacity(0.14)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: compact ? 4 : 6) {
                HStack(spacing: 6) {
                    if spec.isPlural {
                        Image(systemName: spec.symbol)
                            .font(.system(size: compact ? 22 : 28, weight: .semibold))
                        Image(systemName: spec.symbol)
                            .font(.system(size: compact ? 20 : 25, weight: .semibold))
                            .opacity(0.82)
                    } else {
                        Image(systemName: spec.symbol)
                            .font(.system(size: compact ? 26 : 34, weight: .semibold))
                    }

                    if let secondarySymbol = spec.secondarySymbol {
                        Image(systemName: secondarySymbol)
                            .font(.system(size: compact ? 18 : 22, weight: .medium))
                            .opacity(0.85)
                    }
                }
                .foregroundStyle(spec.primaryColor)

                if let cueBadge = spec.cueBadge {
                    HStack(spacing: 4) {
                        if let cueIcon = spec.cueIcon {
                            Image(systemName: cueIcon)
                                .font(.caption2.weight(.bold))
                        }
                        Text(cueBadge)
                            .font(.caption2.weight(.semibold))
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(.ultraThinMaterial, in: Capsule())
                    .foregroundStyle(.primary)
                }
            }
            .padding(8)
        }
    }

    /// Deterministic visual signature used to verify that 4 cards in a 2×2 grid render distinctly.
    public nonisolated static func visualSignature(conceptKey: String, contrastValue: String = "") -> String {
        let spec = visualSpec(for: conceptKey, contrastValue: contrastValue, dominantColors: [])
        return "\(spec.symbol)|\(spec.secondarySymbol ?? "")|\(spec.colorTag)|\(spec.isPlural ? "P" : "S")|\(spec.cueBadge ?? "")"
    }

    private struct VisualSpec: Sendable {
        let symbol: String
        let secondarySymbol: String?
        let primaryColor: Color
        let secondaryColor: Color
        let colorTag: String
        let isPlural: Bool
        let cueIcon: String?
        let cueBadge: String?
    }

    private nonisolated static func visualSpec(
        for conceptKey: String,
        contrastValue: String,
        dominantColors: [String]
    ) -> VisualSpec {
        let key = "\(conceptKey) \(contrastValue)".lowercased()
        let keyWords = Set(key.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty })

        let isPlural = key.contains("plural") || key.contains("friends") || key.contains("men_") || key.contains("women_") || key.contains("children") || key.contains("apples") || key.contains("cats_") || key.contains("books_")
        let isNegated = key.contains("neg") || key.contains("no_") || key.contains("not_") || keyWords.contains("no") || keyWords.contains("not") || keyWords.contains("kein") || keyWords.contains("pas")
        let isDirectional = key.contains("into") || key.contains("motion") || key.contains("directional") || key.contains("accusative") || key.contains("put_") || key.contains("onto")
        let isStatic = key.contains("static") || key.contains("dative") || key.contains("standing") || key.contains("resting") || key.contains("lying")
        let isPast = keyWords.contains("past") || key.contains("finished") || key.contains("yesterday")
        let isFuture = keyWords.contains("future") || key.contains("tomorrow") || key.contains("will_")
        let isPresent = keyWords.contains("present") || keyWords.contains("now")

        var symbol = "sparkles"
        var secondary: String?
        var primary: Color = .indigo
        var secondaryColor: Color = .teal
        var colorTag = "indigo"

        func personSecondary() -> String? {
            if key.contains("child") { return "figure.child" }
            if key.contains("woman") || key.contains("women") || key.contains("fem") { return "figure.stand.dress" }
            if key.contains("man") || key.contains("men") || key.contains("friend") { return "figure.stand" }
            return nil
        }

        if key.contains("apple") {
            symbol = "leaf.circle.fill"
            let isGreen = key.contains("green")
            primary = isGreen ? .green : .red
            secondaryColor = isGreen ? .mint : .orange
            colorTag = isGreen ? "green" : "red"
            secondary = personSecondary()
        } else if key.contains("coffee") || key.contains("cafe") || key.contains("bar") || key.contains("cup") || key.contains("tasse") || key.contains("tea") {
            symbol = "cup.and.saucer.fill"
            primary = .brown
            secondaryColor = .orange
            colorTag = "brown"
            if key.contains("bill") || key.contains("pay") {
                secondary = "creditcard.fill"
            } else if key.contains("croissant") || key.contains("bakery") {
                secondary = "birthday.cake.fill"
            } else {
                secondary = personSecondary()
            }
        } else if key.contains("bread") || key.contains("pastry") || key.contains("croissant") {
            symbol = "birthday.cake.fill"
            primary = .orange
            secondaryColor = .yellow
            colorTag = "orange"
            secondary = personSecondary() ?? "basket.fill"
        } else if key.contains("water") || key.contains("drink") {
            symbol = "drop.fill"
            primary = .cyan
            secondaryColor = .blue
            colorTag = "cyan"
            secondary = personSecondary()
        } else if key.contains("dog") {
            symbol = "dog.fill"
            primary = .brown
            secondaryColor = .orange
            colorTag = "brown"
            secondary = key.contains("park") ? "tree.fill" : nil
        } else if key.contains("cat") {
            symbol = "cat.fill"
            primary = .orange
            secondaryColor = .yellow
            colorTag = "orange"
        } else if key.contains("train") || key.contains("station") || key.contains("ticket") || key.contains("travel") {
            symbol = "tram.fill"
            secondary = "ticket.fill"
            primary = .blue
            secondaryColor = .cyan
            colorTag = "blue"
        } else if key.contains("weather") || key.contains("rain") || key.contains("sun") {
            let isRain = key.contains("rain")
            symbol = isRain ? "cloud.rain.fill" : "sun.max.fill"
            primary = isRain ? .blue : .orange
            secondaryColor = .cyan
            colorTag = isRain ? "blue" : "orange"
        } else if key.contains("park") || key.contains("tree") || key.contains("walk") {
            symbol = isDirectional ? "figure.walk" : "tree.fill"
            secondary = isDirectional ? "tree.fill" : (personSecondary() ?? "figure.stand")
            primary = .green
            secondaryColor = .mint
            colorTag = "green"
        } else if key.contains("book") || key.contains("library") || key.contains("read") || key.contains("film") {
            symbol = key.contains("film") ? "film.fill" : "book.fill"
            primary = key.contains("white") ? .slateBlue : .blue
            secondaryColor = .indigo
            colorTag = key.contains("white") ? "slate" : "blue"
            secondary = personSecondary()
        } else if key.contains("ball") {
            symbol = "soccerball"
            primary = .red
            secondaryColor = .pink
            colorTag = "red"
        } else if key.contains("shovel") || key.contains("pala") {
            symbol = "hammer.fill"
            primary = .teal
            secondaryColor = .cyan
            colorTag = "teal"
        } else if key.contains("market") || key.contains("shop") || key.contains("store") {
            symbol = "storefront.fill"
            secondary = "basket.fill"
            primary = .orange
            secondaryColor = .pink
            colorTag = "orange"
        } else if key.contains("restaurant") || key.contains("dinner") || key.contains("menu") {
            symbol = "fork.knife"
            primary = .purple
            secondaryColor = .pink
            colorTag = "purple"
        } else if key.contains("wheel") || key.contains("bike") || key.contains("rad") {
            symbol = "bicycle"
            primary = .teal
            secondaryColor = .green
            colorTag = "teal"
        } else if key.contains("doctor") || key.contains("pharmacy") || key.contains("health") {
            symbol = "cross.case.fill"
            primary = .red
            secondaryColor = .orange
            colorTag = "red"
        } else if key.contains("office") || key.contains("meeting") || key.contains("work") || key.contains("debate") {
            symbol = "briefcase.fill"
            secondary = "person.2.fill"
            primary = .indigo
            secondaryColor = .purple
            colorTag = "indigo"
        } else if key.contains("house") || key.contains("home") || key.contains("room") || key.contains("hotel") {
            symbol = "house.fill"
            primary = .indigo
            secondaryColor = .blue
            colorTag = "indigo"
        } else if key.contains("woman") || key.contains("fem") {
            symbol = "figure.stand.dress"
            primary = .pink
            secondaryColor = .purple
            colorTag = "pink"
        } else if key.contains("man") || key.contains("masc") {
            symbol = "figure.stand"
            primary = .blue
            secondaryColor = .indigo
            colorTag = "blue"
        } else if key.contains("child") {
            symbol = "figure.child"
            primary = .mint
            secondaryColor = .green
            colorTag = "mint"
        }

        if dominantColors.contains("red") {
            primary = .red
            colorTag = "red"
        } else if dominantColors.contains("green") {
            primary = .green
            colorTag = "green"
        } else if dominantColors.contains("blue") {
            primary = .blue
            colorTag = "blue"
        }

        var cueIcon: String?
        var cueBadge: String?
        if isNegated {
            cueIcon = "nosign"
            cueBadge = "Negated"
            primary = .gray
            colorTag = "gray"
        } else if isDirectional {
            cueIcon = "arrow.right.circle.fill"
            cueBadge = "Motion →"
        } else if isStatic {
            cueIcon = "mappin.circle.fill"
            cueBadge = "Static"
        } else if key.contains("under") {
            cueIcon = "arrow.down.to.line"
            cueBadge = "Under"
        } else if key.contains("on_top") || key.contains("on_table") {
            cueIcon = "arrow.up.to.line"
            cueBadge = "On top"
        } else if isPast {
            cueIcon = "clock.arrow.circlepath"
            cueBadge = "Past"
        } else if isFuture {
            cueIcon = "clock.badge.checkmark"
            cueBadge = "Future"
        } else if isPresent {
            cueIcon = "clock.fill"
            cueBadge = "Now"
        } else if key.contains("formal") {
            cueIcon = "person.badge.shield.checkmark.fill"
            cueBadge = "Formal"
        } else if key.contains("informal") || key.contains("casual") {
            cueIcon = "face.smiling"
            cueBadge = "Casual"
        } else if isPlural {
            cueIcon = "person.2.fill"
            cueBadge = "Plural"
        }

        return VisualSpec(
            symbol: symbol,
            secondarySymbol: secondary,
            primaryColor: primary,
            secondaryColor: secondaryColor,
            colorTag: colorTag,
            isPlural: isPlural,
            cueIcon: cueIcon,
            cueBadge: cueBadge
        )
    }
}

private extension Color {
    static let slateBlue = Color(red: 0.36, green: 0.45, blue: 0.62)
}
#endif
