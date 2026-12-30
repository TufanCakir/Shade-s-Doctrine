import SpriteKit
import UIKit

// The physics grid stays Cartesian. Only artwork uses the diamond projection.
enum CityArt {
    static func project(_ point: CGPoint) -> CGPoint {
        CGPoint(x: (point.x - point.y) * 0.8, y: (point.x + point.y) * 0.4)
    }

    static func texture(_ kind: Character, variant: Int, accent: UIColor)
        -> SKTexture
    {
        let size = CGSize(width: 80, height: 144)
        let image = UIGraphicsImageRenderer(size: size).image { renderer in
            let c = renderer.cgContext
            c.translateBy(x: 40, y: 120)
            c.scaleBy(x: 1, y: -1)
            func paint(_ hex: Int, _ alpha: CGFloat = 1) -> UIColor {
                UIColor(
                    red: CGFloat(hex >> 16) / 255,
                    green: CGFloat(hex >> 8 & 255) / 255,
                    blue: CGFloat(hex & 255) / 255,
                    alpha: alpha
                )
            }
            func polygon(_ points: [(CGFloat, CGFloat)], _ color: UIColor) {
                c.setFillColor(color.cgColor)
                c.addLines(between: points.map { CGPoint(x: $0.0, y: $0.1) })
                c.closePath()
                c.fillPath()
            }
            func box(
                _ x: CGFloat,
                _ y: CGFloat,
                _ w: CGFloat,
                _ h: CGFloat,
                _ color: UIColor
            ) {
                c.setFillColor(color.cgColor)
                c.fill(CGRect(x: x, y: y, width: w, height: h))
            }
            func oval(
                _ w: CGFloat,
                _ h: CGFloat,
                _ y: CGFloat,
                _ color: UIColor
            ) {
                c.setFillColor(color.cgColor)
                c.fillEllipse(
                    in: CGRect(x: -w / 2, y: y - h / 2, width: w, height: h)
                )
            }
            func block(
                _ w: CGFloat,
                _ h: CGFloat,
                _ top: Int,
                _ left: Int,
                _ right: Int
            ) {
                let d = w / 2
                polygon([(-w, 0), (0, -d), (0, h - d), (-w, h)], paint(left))
                polygon([(0, -d), (w, 0), (w, h), (0, h - d)], paint(right))
                polygon([(-w, h), (0, h + d), (w, h), (0, h - d)], paint(top))
            }
            switch kind {
            case ".":
                block(32.6, 0, 0x30363c, 0, 0)
                let colors = [0x51585c, 0x606468, 0x494f55, 0x565e62, 0x65696a]
                for row in 0..<6 {
                    for col in 0..<4 {
                        let x = CGFloat(col) * 8 - CGFloat(row) * 16 / 3 - 1.33
                        let y = CGFloat(col) * 4 + CGFloat(row) * 8 / 3 - 12.67
                        let color = colors[
                            (row * 7 + col * 3 + variant * (row + 1))
                                % colors.count
                        ]
                        polygon(
                            [
                                (x - 6, y - 0.6), (x - 1.3, y - 3),
                                (x + 6, y + 0.6), (x + 1.3, y + 3),
                            ],
                            paint(color)
                        )
                    }
                }
            case "H":
                block(32, 63, 0x65554a, 0x70685c, 0x403e3c)
                for side: CGFloat in [-1, 1] {
                    c.saveGState()
                    c.concatenate(
                        CGAffineTransform(
                            a: side,
                            b: 0.5,
                            c: 0,
                            d: 1,
                            tx: 0,
                            ty: -16
                        )
                    )
                    for y in stride(from: 4, to: 62, by: 8) {
                        box(0, CGFloat(y), 32, 1, paint(0x171c22, 0.35))
                        box(
                            y % 16 == 4 ? 8 : 21,
                            CGFloat(y),
                            1,
                            8,
                            paint(0x171c22, 0.3)
                        )
                    }
                    for x: CGFloat in [0, 29] {
                        box(x, 0, 3, 63, paint(0x312922))
                    }
                    box(0, 31, 32, 4, paint(0x362b26))
                    box(9, 37, 14, 20, paint(0x241e1b))
                    box(
                        11,
                        39,
                        10,
                        16,
                        paint(variant == 1 ? 0xf3bc70 : 0x222c34)
                    )
                    box(15, 39, 2, 16, paint(0x41332c))
                    box(10, 47, 12, 2, paint(0x41332c))
                    box(7, 36, 18, 2, paint(0xada18d))
                    c.restoreGState()
                }
                polygon(
                    [(-35, 62), (0, 94), (35, 62), (0, 44)],
                    paint(0x252930)
                )
                polygon([(-35, 65), (0, 96), (0, 47)], paint(0x72443b))
                polygon([(35, 65), (0, 96), (0, 47)], paint(0x472e30))
                for i in 1...6 {
                    let t = CGFloat(i) / 7
                    let w = 35 * t
                    let y = 96 - 49 * t
                    polygon(
                        [
                            (-w, y + w / 2), (0, y), (w, y + w / 2),
                            (0, y - 1.6),
                        ],
                        paint(0x221f23, 0.65)
                    )
                }
            case "#", "P":
                let w: CGFloat = kind == "#" ? 32 : 23
                let h: CGFloat = kind == "#" ? 31 : 48
                block(w, h, 0x858787, 0x535960, 0x353c44)
                for y in stride(from: CGFloat(8), through: h, by: 8) {
                    polygon(
                        [
                            (-w, y), (0, y - w / 2), (w, y),
                            (0, y - w / 2 - 1.6),
                        ],
                        paint(0x222832)
                    )
                }
                polygon(
                    [(-w, h), (0, h - w / 2), (w, h), (0, h - w / 2 - 3)],
                    paint(0xa6a7a1)
                )
            case "B":
                oval(38, 15, -2, paint(0, 0.4))
                box(-13, 0, 26, 28, paint(0x633e28))
                for x in stride(from: -12, through: 10, by: 5) {
                    box(
                        CGFloat(x),
                        0,
                        3,
                        28,
                        paint(x < 0 ? 0x97633a : 0x79492b)
                    )
                }
                for y: CGFloat in [0, 6, 21, 28] {
                    oval(28, 12, y, paint(0x242a2c))
                    oval(26, 10, y + 2, paint(0x916039))
                }
                oval(23, 8, 30, paint(0xb3804d))
            case "L":
                box(-2, 0, 4, 45, paint(0x282425))
                box(-6, 38, 12, 17, paint(0x30271f))
                c.setShadow(
                    offset: .zero,
                    blur: 14,
                    color: UIColor.orange.cgColor
                )
                box(-4, 40, 8, 13, paint(0xffda86))
                polygon([(-9, 55), (0, 63), (9, 55)], paint(0x30271f))
            case "D":
                block(32, 6, 0x76604a, 0x47372b, 0x352c27)
                for i in 1...5 {
                    let x = CGFloat(i) * 5.33
                    polygon(
                        [
                            (x - 32, 6 + x / 2), (x, x / 2 - 10),
                            (x, x / 2 - 11),
                        ],
                        paint(0x30251e)
                    )
                }
            case "E":
                for y: CGFloat in [9, 21] {
                    polygon(
                        [(-15, y), (0, y + 11), (15, y), (0, y + 5)],
                        accent
                    )
                }
            default: break
            }
        }
        return SKTexture(image: image)
    }
}
