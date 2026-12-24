//
//  DropPicture.swift
//  VariorumTests
//
//  **What a held drag changes on a mounted face, as drawn**: two pictures of
//  the same view, compared point by point. A light's rule can answer rightly
//  and its ink still be the ground's own, so a pin that asks only the rule
//  passes over a light nobody can see; this one asks the pixels.
//

import AppKit
import CoreGraphics
import Testing

@MainActor
struct DropPicture {
    private let pixels: [UInt8]
    private let width: Int
    private let height: Int
    private let scale: CGFloat

    /// The view as it draws now, in sRGB, its first row at the top.
    init(_ view: NSView) throws {
        view.layoutSubtreeIfNeeded()
        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        let image = try #require(rep.cgImage)
        let (width, height) = (image.width, image.height)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        try #require(drawn)
        self.pixels = pixels
        self.width = width
        self.height = height
        scale = CGFloat(width) / max(view.bounds.width, 1)
    }

    /// The points of `region` (the view's own space, from its top left) whose
    /// colour differs from `before`'s by at least `ratio` to 1. WCAG asks 3 to
    /// 1 of a mark that says something; just over 1 finds any change at all.
    /// Two pictures of different sizes, or a region off the picture, say nothing:
    /// that is an issue of the pin's own, never a quiet "no change".
    func changes(since before: DropPicture, in region: CGRect, contrast ratio: Double) -> [CGPoint] {
        let whole = CGRect(x: 0, y: 0, width: CGFloat(width) / scale, height: CGFloat(height) / scale)
        let inside = region.intersection(whole)
        guard before.width == width, before.height == height, !inside.isEmpty else {
            Issue.record("nothing to compare: \(region) in \(whole), before \(before.width) by \(before.height)")
            return []
        }
        let columns = Int(inside.minX * scale)..<min(width, Int(inside.maxX * scale))
        let rows = Int(inside.minY * scale)..<min(height, Int(inside.maxY * scale))
        var found: [CGPoint] = []
        for y in rows {
            for x in columns {
                let at = (y * width + x) * 4
                if pixels[at] == before.pixels[at], pixels[at + 1] == before.pixels[at + 1],
                   pixels[at + 2] == before.pixels[at + 2] { continue }
                let (one, other) = (luminance(at), before.luminance(at))
                if (max(one, other) + 0.05) / (min(one, other) + 0.05) >= ratio {
                    found.append(CGPoint(x: (CGFloat(x) + 0.5) / scale, y: (CGFloat(y) + 0.5) / scale))
                }
            }
        }
        return found
    }

    private func luminance(_ at: Int) -> Double {
        func linear(_ byte: UInt8) -> Double {
            let value = Double(byte) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(pixels[at]) + 0.7152 * linear(pixels[at + 1]) + 0.0722 * linear(pixels[at + 2])
    }
}

extension Collection where Element == CGPoint {
    /// The box the points cover, nil for none.
    var box: CGRect? {
        guard let first else { return nil }
        return reduce(CGRect(origin: first, size: .zero)) { $0.union(CGRect(origin: $1, size: .zero)) }
    }
}
