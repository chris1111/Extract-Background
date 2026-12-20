// Extract-Background — remove (or keep only) the background of an image using Apple Vision.
// Requires macOS 14 Sonoma or later.
// Copyright © 2026 chris1111
// Usage:
//   Extract-Background image.png                 -> image-Extract-Background.png (subject only, transparent background)
//   Extract-Background image.png out.png         -> out.png
//   Extract-Background --background image.png    -> image-bg.png     (background only, subject transparent)

import Foundation
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(1)
}

var args = Array(CommandLine.arguments.dropFirst())
var keepBackground = false
if let i = args.firstIndex(of: "--background") {
    keepBackground = true
    args.remove(at: i)
}

guard args.count >= 1 else {
    fail("Usage: Extract-Background [--background] <input> [output.png]")
}

let inURL = URL(fileURLWithPath: args[0])
let suffix = keepBackground ? "-bg" : "-Extract-Background"
let outURL = args.count >= 2
    ? URL(fileURLWithPath: args[1])
    : inURL.deletingPathExtension()
        .deletingLastPathComponent()
        .appendingPathComponent(inURL.deletingPathExtension().lastPathComponent + suffix + ".png")

guard let image = CIImage(contentsOf: inURL, options: [.applyOrientationProperty: true]) else {
    fail("Cannot read image: \(inURL.path)")
}

let handler = VNImageRequestHandler(ciImage: image)
let request = VNGenerateForegroundInstanceMaskRequest()

do {
    try handler.perform([request])
} catch {
    fail("Vision error: \(error.localizedDescription)")
}

guard let observation = request.results?.first, !observation.allInstances.isEmpty else {
    fail("No subject detected in \(inURL.lastPathComponent)")
}

let maskBuffer: CVPixelBuffer
do {
    maskBuffer = try observation.generateScaledMaskForImage(forInstances: observation.allInstances,
                                                            from: handler)
} catch {
    fail("Mask error: \(error.localizedDescription)")
}

var mask = CIImage(cvPixelBuffer: maskBuffer)
if keepBackground {
    let invert = CIFilter.colorInvert()
    invert.inputImage = mask
    mask = invert.outputImage ?? mask
}

let blend = CIFilter.blendWithRedMask()
blend.inputImage = image
blend.backgroundImage = CIImage.empty()
blend.maskImage = mask

guard let output = blend.outputImage?.cropped(to: image.extent) else {
    fail("Blend failed")
}

let colorSpace = image.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!
do {
    try CIContext().writePNGRepresentation(of: output, to: outURL, format: .RGBA8, colorSpace: colorSpace)
} catch {
    fail("Cannot write \(outURL.path): \(error.localizedDescription)")
}

print("Saved: \(outURL.path)")
