import AppKit

let arguments = CommandLine.arguments
guard arguments.count == 4 else {
    FileHandle.standardError.write(Data("usage: compare-renders.swift <references> <renders> <diffs>\n".utf8))
    exit(2)
}
let references = URL(fileURLWithPath: arguments[1], isDirectory: true)
let renders = URL(fileURLWithPath: arguments[2], isDirectory: true)
let diffs = URL(fileURLWithPath: arguments[3], isDirectory: true)
let channelTolerance = 24
let reach = 3
let inMotion = try! Regex(#"-\d+ms(-dark|-light)?\.png$|-film\.png$"#)
let changedShare = 0.0005

func names(in folder: URL) -> Set<String> {
    let files = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
    return Set(files.filter { $0.hasSuffix(".png") && $0.firstMatch(of: inMotion) == nil })
}

func bitmap(_ url: URL) -> NSBitmapImageRep? {
    guard let data = try? Data(contentsOf: url), let image = NSBitmapImageRep(data: data) else { return nil }
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: image.pixelsWide, pixelsHigh: image.pixelsHigh, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: image.pixelsWide * 4, bitsPerPixel: 32)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(x: 0, y: 0, width: image.pixelsWide, height: image.pixelsHigh))
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

func difference(_ old: NSBitmapImageRep, _ new: NSBitmapImageRep, writingTo url: URL) -> Double? {
    guard old.pixelsWide == new.pixelsWide, old.pixelsHigh == new.pixelsHigh,
        let a = old.bitmapData, let b = new.bitmapData
    else { return nil }
    let marked = new.copy() as! NSBitmapImageRep
    let m = marked.bitmapData!
    let width = old.pixelsWide
    let height = old.pixelsHigh
    func close(_ x: UnsafeMutablePointer<UInt8>, _ i: Int, _ y: UnsafeMutablePointer<UInt8>, _ j: Int) -> Bool {
        (0..<4).allSatisfy { abs(Int(x[i + $0]) - Int(y[j + $0])) <= channelTolerance }
    }
    func matchesNearby(_ x: UnsafeMutablePointer<UInt8>, _ y: UnsafeMutablePointer<UInt8>, _ col: Int, _ row: Int) -> Bool {
        let offset = (row * width + col) * 4
        for dy in -reach...reach {
            for dx in -reach...reach {
                let c = col + dx
                let r = row + dy
                guard c >= 0, c < width, r >= 0, r < height else { continue }
                if close(x, offset, y, (r * width + c) * 4) { return true }
            }
        }
        return false
    }
    var changed = 0
    for row in 0..<height {
        for col in 0..<width {
            let offset = (row * width + col) * 4
            if close(a, offset, b, offset) || (matchesNearby(a, b, col, row) && matchesNearby(b, a, col, row)) {
                for channel in 0..<3 { m[offset + channel] = UInt8(Int(m[offset + channel]) / 3) }
            } else {
                changed += 1
                m[offset] = 255
                m[offset + 1] = 0
                m[offset + 2] = 64
                m[offset + 3] = 255
            }
        }
    }
    let share = Double(changed) / Double(width * height)
    if share > changedShare { try? marked.representation(using: .png, properties: [:])?.write(to: url) }
    return share
}

try? FileManager.default.removeItem(at: diffs)
try FileManager.default.createDirectory(at: diffs, withIntermediateDirectories: true)
let old = names(in: references)
let new = names(in: renders)
var changed: [String] = []
for name in new.intersection(old).sorted() {
    guard let a = bitmap(references.appending(path: name)), let b = bitmap(renders.appending(path: name)) else { continue }
    let url = diffs.appending(path: name)
    if let share = difference(a, b, writingTo: url) {
        if share > changedShare { changed.append("\(name) (\(String(format: "%.2f", share * 100)) % of pixels)") }
    } else {
        changed.append("\(name) (size changed)")
        try? FileManager.default.copyItem(at: renders.appending(path: name), to: url)
    }
}
let added = new.subtracting(old).sorted()
if !changed.isEmpty { print("diffs in \(diffs.path)") }
for name in changed { print("changed  \(name)") }
for name in added { print("new      \(name)") }
print("\(changed.count) changed, \(added.count) new, \(new.count - changed.count - added.count) unchanged")
exit(changed.isEmpty && added.isEmpty ? 0 : 1)
