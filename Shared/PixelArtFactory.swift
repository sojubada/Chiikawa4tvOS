import UIKit
import SpriteKit

/// 16x16 도트 스프라이트를 CoreGraphics로 런타임 생성 (4K TV .nearest 필터 선명도 유지)
enum PixelArtFactory {
    private static var cache: [String: SKTexture] = [:]

    static func texture(for character: PetCharacter, frame: Int) -> SKTexture {
        let key = "\(character.rawValue)_\(frame)"
        if let cached = cache[key] { return cached }

        let grid = spriteGrid(for: character, frame: frame)
        let palette = spritePalette(for: character)
        let texture = renderTexture(grid: grid, palette: palette, pixelScale: 10)
        cache[key] = texture
        return texture
    }

    static func snackTexture(for snack: SnackType) -> SKTexture {
        let key = "snack_\(snack.rawValue)"
        if let cached = cache[key] { return cached }

        let grid: [String]
        let palette: [Character: UIColor]

        switch snack {
        case .pudding:
            grid = [
                "....BBBB....",
                "...BBBBBB...",
                "..YYYYYYYY..",
                "..YYYYYYYY..",
                ".YYYYYYYYYY.",
                ".YYYYYYYYYY.",
                "WWWWWWWWWWWW",
                ".WWWWWWWWWW."
            ]
            palette = [
                "B": UIColor(red: 0.45, green: 0.22, blue: 0.10, alpha: 1),
                "Y": UIColor(red: 1.0, green: 0.88, blue: 0.42, alpha: 1),
                "W": UIColor(white: 0.96, alpha: 1)
            ]
        case .ramen:
            grid = [
                "..Y.Y..Y.Y..",
                ".RRRRRRRRRR.",
                "YYYYYYYYYYYY",
                "WWWWWWWWWWWW",
                ".WWWWWWWWWW.",
                "..RRRRRRRR..",
                "...WWWWWW..."
            ]
            palette = [
                "R": UIColor(red: 0.88, green: 0.25, blue: 0.25, alpha: 1),
                "Y": UIColor(red: 0.98, green: 0.85, blue: 0.35, alpha: 1),
                "W": UIColor(white: 0.96, alpha: 1)
            ]
        case .cookie:
            grid = [
                "..BBBBBB..",
                ".BBDDBBDB.",
                "BBDBBBBDBB",
                "BBBBDBBBBB",
                "BBDBBBDBBB",
                ".BBDDBBBB.",
                "..BBBBBB.."
            ]
            palette = [
                "B": UIColor(red: 0.82, green: 0.60, blue: 0.36, alpha: 1),
                "D": UIColor(red: 0.32, green: 0.18, blue: 0.10, alpha: 1)
            ]
        case .strawberry:
            grid = [
                "...GGGG...",
                "..GGRRGG..",
                ".RRRRRRRR.",
                ".RWRRRRWR.",
                "..RRRRRR..",
                "...RWRR...",
                "....RR...."
            ]
            palette = [
                "G": UIColor(red: 0.25, green: 0.72, blue: 0.35, alpha: 1),
                "R": UIColor(red: 0.95, green: 0.22, blue: 0.30, alpha: 1),
                "W": UIColor(red: 1.0, green: 0.95, blue: 0.80, alpha: 1)
            ]
        }

        let texture = renderTexture(grid: grid, palette: palette, pixelScale: 8)
        cache[key] = texture
        return texture
    }

    private static func spritePalette(for character: PetCharacter) -> [Character: UIColor] {
        switch character {
        case .chiikawa:
            return [
                "O": UIColor(red: 0.22, green: 0.18, blue: 0.18, alpha: 1),
                "W": UIColor(red: 0.99, green: 0.98, blue: 0.97, alpha: 1),
                "P": UIColor(red: 1.00, green: 0.68, blue: 0.74, alpha: 1),
                "H": UIColor(red: 0.99, green: 0.98, blue: 0.97, alpha: 1)
            ]
        case .hachiware:
            return [
                "O": UIColor(red: 0.20, green: 0.20, blue: 0.24, alpha: 1),
                "W": UIColor(red: 0.99, green: 0.99, blue: 1.00, alpha: 1),
                "P": UIColor(red: 1.00, green: 0.70, blue: 0.76, alpha: 1),
                "H": UIColor(red: 0.35, green: 0.65, blue: 0.92, alpha: 1)
            ]
        case .usagi:
            return [
                "O": UIColor(red: 0.28, green: 0.22, blue: 0.14, alpha: 1),
                "W": UIColor(red: 1.00, green: 0.94, blue: 0.72, alpha: 1),
                "P": UIColor(red: 1.00, green: 0.66, blue: 0.68, alpha: 1),
                "H": UIColor(red: 1.00, green: 0.88, blue: 0.56, alpha: 1)
            ]
        case .momonga:
            return [
                "O": UIColor(red: 0.22, green: 0.20, blue: 0.28, alpha: 1),
                "W": UIColor(red: 0.98, green: 0.98, blue: 1.00, alpha: 1),
                "P": UIColor(red: 0.98, green: 0.66, blue: 0.80, alpha: 1),
                "H": UIColor(red: 0.68, green: 0.62, blue: 0.92, alpha: 1)
            ]
        }
    }

    private static func spriteGrid(for character: PetCharacter, frame: Int) -> [String] {
        let isUsagi = (character == .usagi)
        let earRow1 = isUsagi ? "...OO......OO..." : "................"
        let earRow2 = isUsagi ? "...OHO....OHO..." : "...OO......OO..."
        let earRow3 = isUsagi ? "...OHO....OHO..." : "..OHHO....OHHO.."
        let eyes    = (frame == 2) ? "..OWWWO..OWWWO.." : "..OWWOO..OOWWO.."
        let mouth   = (frame == 2) ? "..OPWWOOOOOWPO.." : "..OPWWWOOWWWPO.."
        let feet    = (frame == 1) ? "...OO......OO..." : "....OO....OO...."

        return [
            earRow1,
            earRow2,
            earRow3,
            "..OHHHHHHHHHHO..",
            ".OHHHHHHHHHHHHO.",
            ".OHHWWWWWWWWHHO.",
            ".OWWWWWWWWWWWWO.",
            eyes,
            mouth,
            ".OWWWWWWWWWWWWO.",
            "..OWWWWWWWWWWO..",
            "..OWWWWWWWWWWO..",
            "...OWWWWWWWWO...",
            "...OOWWWWWWO....",
            feet,
            "................"
        ]
    }

    private static func renderTexture(grid: [String], palette: [Character: UIColor], pixelScale: Int) -> SKTexture {
        let rows = grid.count
        let cols = grid.first?.count ?? 16
        let width = cols * pixelScale
        let height = rows * pixelScale

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setAllowsAntialiasing(false)
            cg.interpolationQuality = .none

            for (r, line) in grid.enumerated() {
                for (c, ch) in line.enumerated() {
                    guard let color = palette[ch] else { continue }
                    cg.setFillColor(color.cgColor)
                    let rect = CGRect(x: c * pixelScale, y: r * pixelScale, width: pixelScale, height: pixelScale)
                    cg.fill(rect)
                }
            }
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        return texture
    }
}
