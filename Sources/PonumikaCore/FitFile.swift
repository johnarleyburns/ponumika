import Foundation

/// Garmin's FIT activity files: one session in, one file out, and back. Only what was
/// recorded is written; nothing is filled in. Field numbers are from Garmin's public FIT
/// profile, checked with Garmin's own reader.
public enum FitFile {
    /// 1989-12-31 00:00 UTC, where FIT time starts.
    static let epoch = 631_065_600.0

    /// FIT sport and sub-sport of each activity that has one. Chores and rest have none.
    static let sports: [String: (sport: UInt8, sub: UInt8)] = [
        "run": (1, 0), "cyc": (2, 0), "ell": (4, 15), "stairs": (4, 16), "swim": (5, 0), "str": (10, 20), "yoga": (10, 43),
        "walk": (11, 0), "row": (15, 0), "box": (47, 0), "med": (67, 0), "dance": (83, 0)
    ]

    static func activityID(sport: Int, sub: Int) -> String? {
        switch (sport, sub) {
        case (17, _): return "walk" // a hike
        case (4, 1), (4, 45), (4, 27): return sub == 27 ? "walk" : "run" // treadmills
        case (4, 5), (4, 6): return "cyc"
        case (4, 14): return "row"
        default: break
        }
        if let exact = sports.first(where: { Int($0.value.sport) == sport && Int($0.value.sub) == sub })?.key { return exact }
        // "Training" and "fitness equipment" say nothing alone.
        return [4, 10].contains(sport) ? nil : sports.first { Int($0.value.sport) == sport }?.key
    }

    // MARK: Writing

    private enum Value {
        case u8(UInt8), u16(UInt16), u32(UInt32), i32(Int32), text(String)

        var type: UInt8 {
            switch self {
            case .u8: 0x02
            case .u16: 0x84
            case .u32: 0x86
            case .i32: 0x85
            case .text: 0x07
            }
        }
        var bytes: [UInt8] {
            func little<T: FixedWidthInteger>(_ v: T) -> [UInt8] { withUnsafeBytes(of: v.littleEndian) { Array($0) } }
            switch self {
            case .u8(let v): return [v]
            case .u16(let v): return little(v)
            case .u32(let v): return little(v)
            case .i32(let v): return little(v)
            case .text(let s):
                // At most 63 bytes, whole characters only, closed with a zero.
                var out: [UInt8] = []
                for c in s { let b = Array(String(c).utf8); if out.count + b.count > 63 { break }; out += b }
                return out + [0]
            }
        }
    }

    private struct Writer {
        var body = Data()
        var lastShape: [UInt8] = []

        /// A message with its own description, left out when it is the same as the one before.
        mutating func add(_ message: UInt16, _ fields: [(UInt8, Value)]) {
            var shape: [UInt8] = [0x40, 0, 0, UInt8(message & 0xff), UInt8(message >> 8), UInt8(fields.count)]
            for (number, value) in fields { shape += [number, UInt8(value.bytes.count), value.type] }
            if shape != lastShape { body.append(contentsOf: shape); lastShape = shape }
            body.append(0)
            for (_, value) in fields { body.append(contentsOf: value.bytes) }
        }
    }

    static func crc(_ data: some Sequence<UInt8>) -> UInt16 {
        let table: [UInt16] = [0x0000, 0xCC01, 0xD801, 0x1400, 0xF001, 0x3C00, 0x2800, 0xE401,
                               0xA001, 0x6C00, 0x7800, 0xB401, 0x5000, 0x9C01, 0x8801, 0x4400]
        var crc: UInt16 = 0
        for byte in data {
            for nibble in [byte & 0xF, byte >> 4] {
                let t = table[Int(crc & 0xF)]
                crc = ((crc >> 4) & 0x0FFF) ^ t ^ table[Int(nibble)]
            }
        }
        return crc
    }

    /// Nil for an activity FIT has no sport for.
    public static func data(for r: RunRecord, name: String, route: [RoutePoint]? = nil) -> Data? {
        guard let kind = sports[r.activityID] else { return nil }
        let start = UInt32(max(0, r.startedAt.timeIntervalSince1970 - epoch))
        let points = (route ?? []).filter { $0.t >= 0 }
        let elapsed = UInt32(max(Double(r.seconds), points.last?.t ?? 0))
        let end = start + elapsed
        var w = Writer()
        w.add(0, [(0, .u8(4)), (1, .u16(255)), (2, .u16(0)), (4, .u32(start))])
        w.add(21, [(253, .u32(start)), (0, .u8(0)), (1, .u8(0))])

        // The distance along the route, fitted to the total that history shows.
        var along: [Double] = []
        for (i, p) in points.enumerated() { along.append(i == 0 ? 0 : along[i - 1] + p.distance(to: points[i - 1])) }
        let total = r.outdoor?.distanceMeters
        let fit = (total ?? 0) > 0 && (along.last ?? 0) > 0 ? total! / along.last! : 1
        var lastSecond: UInt32?
        for (p, meters) in zip(points, along) {
            let second = start + UInt32(p.t)
            guard second != lastSecond else { continue }
            lastSecond = second
            func half(_ degrees: Double) -> Int32 { Int32(clamping: Int((degrees * 2_147_483_648 / 180).rounded())) }
            w.add(20, [(253, .u32(second)), (0, .i32(half(p.lat))), (1, .i32(half(p.lon))),
                       (5, .u32(UInt32(max(0, meters * fit * 100)))), (78, .u32(UInt32(max(0, (p.elevation + 500) * 5))))])
        }
        if points.isEmpty { // the file must hold at least one; the time is all that is known
            w.add(20, [(253, .u32(start))])
            w.add(20, [(253, .u32(end))])
        }

        // Sets, with each exercise's own name. FIT's list of exercises is not ours.
        var number: UInt16 = 0
        for (i, e) in (r.strength ?? []).enumerated() {
            for s in e.sets {
                var fields: [(UInt8, Value)] = [(254, .u32(end)), (10, .u16(number)), (5, .u8(1)), (7, .u16(65534)), (8, .u16(UInt16(i)))]
                if e.isTimed { fields.append((0, .u32(UInt32(max(0, s.reps)) * 1000))) } else { fields.append((3, .u16(UInt16(clamping: s.reps)))) }
                fields.append((4, .u16(UInt16(clamping: Int((s.weight * 0.45359237 * 16).rounded())))))
                w.add(225, fields)
                number += 1
            }
        }
        for (i, e) in (r.strength ?? []).enumerated() {
            w.add(264, [(254, .u16(UInt16(i))), (0, .u16(65534)), (1, .u16(UInt16(i))), (2, .text(e.name))])
        }

        w.add(21, [(253, .u32(end)), (0, .u8(0)), (1, .u8(4))])
        let time: [(UInt8, Value)] = [(253, .u32(end)), (254, .u16(0)), (2, .u32(start)), (7, .u32(elapsed * 1000)), (8, .u32(UInt32(r.seconds) * 1000))]
        func totals(heart: UInt8, climb: UInt8) -> [(UInt8, Value)] {
            var f: [(UInt8, Value)] = []
            if let total { f.append((9, .u32(UInt32(max(0, total * 100))))) }
            if let h = r.heart { f += [(heart, .u8(UInt8(clamping: h.average))), (heart + 1, .u8(UInt8(clamping: h.highest)))] }
            if let c = r.outdoor?.elevation { f += [(climb, .u16(UInt16(clamping: Int(c.gain.rounded())))), (climb + 1, .u16(UInt16(clamping: Int(c.loss.rounded()))))] }
            return f
        }
        w.add(19, time + totals(heart: 15, climb: 21) + [(0, .u8(9)), (1, .u8(1)), (25, .u8(kind.sport)), (39, .u8(kind.sub))])
        w.add(18, time + totals(heart: 16, climb: 22) + [(0, .u8(8)), (1, .u8(1)), (5, .u8(kind.sport)), (6, .u8(kind.sub)),
                                                         (25, .u16(0)), (26, .u16(1)), (110, .text(name))])
        w.add(34, [(253, .u32(end)), (0, .u32(UInt32(r.seconds) * 1000)), (1, .u16(1)), (2, .u8(0)), (3, .u8(26)), (4, .u8(1))])

        var head: [UInt8] = [14, 0x20] + Value.u16(2195).bytes + Value.u32(UInt32(w.body.count)).bytes + Array(".FIT".utf8)
        head += Value.u16(crc(head)).bytes
        var file = Data(head) + w.body
        file.append(contentsOf: Value.u16(crc(file)).bytes)
        return file
    }

    // MARK: Reading

    /// The workouts in a FIT file; nil when it is not a whole, undamaged FIT file.
    public static func workouts(in data: Data) -> [ImportedWorkout]? {
        let b = [UInt8](data)
        guard b.count > 16, b[0] >= 12, String(decoding: b[8..<12], as: UTF8.self) == ".FIT" else { return nil }
        let size = Int(b[4]) | Int(b[5]) << 8 | Int(b[6]) << 16 | Int(b[7]) << 24
        let start = Int(b[0]), stop = start + size
        guard size > 0, stop + 2 <= b.count, crc(b[0..<(stop + 2)]) == 0 else { return nil }

        struct Shape { var message = 0; var isBig = false; var fields: [(number: Int, size: Int, type: UInt8)] = []; var extra = 0 }
        var shapes: [Int: Shape] = [:]
        var i = start
        var clock = 0
        var records: [[Int: Int]] = [], sessions: [[Int: Int]] = []

        func number(_ at: Int, _ size: Int, _ type: UInt8, _ isBig: Bool) -> Int? {
            let signed = [0x01, 0x03, 0x05, 0x0E].contains(type & 0x1F)
            let whole = [0x00, 0x01, 0x02, 0x0A, 0x0D, 0x03, 0x04, 0x0B, 0x05, 0x06, 0x0C, 0x0E, 0x0F, 0x10].contains(type & 0x1F)
            guard whole, [1, 2, 4].contains(size) else { return nil }
            var v: UInt32 = 0
            for k in 0..<size { v |= UInt32(b[at + (isBig ? size - 1 - k : k)]) << UInt32(8 * k) }
            let top = UInt32(truncatingIfNeeded: (UInt64(1) << UInt64(8 * size)) - 1)
            if signed {
                if v == top >> 1 { return nil } // FIT's "not known"
                return size == 1 ? Int(Int8(truncatingIfNeeded: v)) : size == 2 ? Int(Int16(truncatingIfNeeded: v)) : Int(Int32(truncatingIfNeeded: v))
            }
            return v == top ? nil : Int(v)
        }

        while i < stop {
            let head = b[i]
            i += 1
            if head & 0xC0 == 0x40 { // what a kind of message looks like
                guard i + 5 <= stop else { return nil }
                var s = Shape()
                s.isBig = b[i + 1] == 1
                s.message = s.isBig ? Int(b[i + 2]) << 8 | Int(b[i + 3]) : Int(b[i + 3]) << 8 | Int(b[i + 2])
                let n = Int(b[i + 4])
                i += 5
                guard i + 3 * n <= stop else { return nil }
                for k in 0..<n { s.fields.append((Int(b[i + 3 * k]), Int(b[i + 3 * k + 1]), b[i + 3 * k + 2])) }
                i += 3 * n
                if head & 0x20 != 0 { // fields a maker added: skipped
                    guard i < stop else { return nil }
                    let n = Int(b[i])
                    i += 1
                    guard i + 3 * n <= stop else { return nil }
                    for k in 0..<n { s.extra += Int(b[i + 3 * k + 1]) }
                    i += 3 * n
                }
                shapes[Int(head & 0x0F)] = s
                continue
            }
            let isShort = head & 0x80 != 0 // the time is in the first byte
            guard let s = shapes[Int(isShort ? head >> 5 & 0x3 : head & 0x0F)] else { return nil }
            guard i + s.fields.reduce(s.extra, { $0 + $1.size }) <= stop else { return nil }
            var values: [Int: Int] = [:]
            for f in s.fields {
                if let v = number(i, f.size, f.type, s.isBig) { values[f.number] = v }
                i += f.size
            }
            i += s.extra
            if isShort {
                clock += (Int(head & 0x1F) - clock) & 0x1F
                values[253] = clock
            } else if let t = values[253] { clock = t }
            if s.message == 20 { records.append(values) }
            if s.message == 18 { sessions.append(values) }
        }

        return sessions.compactMap { s in
            guard let begin = s[2], let time = s[8] ?? s[7] else { return nil }
            let last = s[253] ?? begin + (s[7] ?? time) / 1000
            let points = records.compactMap { r -> RoutePoint? in
                guard let t = r[253], t >= begin, t <= last, let lat = r[0], let lon = r[1] else { return nil }
                let height = (r[78] ?? r[2]).map { Double($0) / 5 - 500 } ?? 0
                return RoutePoint(t: Double(t - begin), lat: Double(lat) * 180 / 2_147_483_648, lon: Double(lon) * 180 / 2_147_483_648, elevation: height)
            }
            var climb: ElevationChange?
            if s[22] != nil || s[23] != nil { climb = ElevationChange(gain: Double(s[22] ?? 0), loss: Double(s[23] ?? 0)) }
            return ImportedWorkout(activityID: activityID(sport: s[5] ?? 0, sub: s[6] ?? 0), start: Date(timeIntervalSince1970: Double(begin) + epoch),
                                   seconds: time / 1000, meters: s[9].map { Double($0) / 100 }, climb: climb,
                                   averageHeart: s[16], highestHeart: s[17], route: points)
        }
    }
}
