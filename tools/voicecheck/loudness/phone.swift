import AVFoundation
import Foundation

// Renders lines with the system's Croatian voice, the way Fleka asks for them, and saves the untouched samples.
// Also: how `write` ends, how long it takes, and whether volume above 1 or SSML makes it any louder.
setvbuf(stdout, nil, _IONBF, 0)
let out = URL(fileURLWithPath: CommandLine.arguments[1])
try! FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

let lines = [
    ("a", "Dobar dan, ja sam Fleka."), ("b", "Kuća je velika i stara."), ("c", "Vlak dolazi svaki dan. Točno u ponoć."),
    ("d", "Umorna sam i gladna sam."), ("e", "Hvala na knjizi! A gdje je kolač?"), ("f", "mačka"), ("g", "Ne vidim ga."),
    ("h", "Želim ovu."), ("i", "Jučer sam bila u gradu s bratom, ali nismo kupili ništa."), ("j", "noć"),
]

final class Taker: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    let lock = NSLock()
    var samples: [Float] = [], rate = 0.0, format = "", first = -1.0, last = -1.0, empty = false, finished = false, cancelled = false, buffers = 0, thread = ""
    let start = Date()
    func take(_ buffer: AVAudioBuffer) {
        lock.lock(); defer { lock.unlock() }
        guard let pcm = buffer as? AVAudioPCMBuffer else { return print("  not PCM: \(buffer)") }
        thread = Thread.isMainThread ? "main" : "other"
        if pcm.frameLength == 0 { empty = true; return }
        buffers += 1
        last = Date().timeIntervalSince(start)
        if first < 0 { first = last; rate = pcm.format.sampleRate; format = pcm.format.description }
        let count = Int(pcm.frameLength)
        if let f = pcm.floatChannelData { samples += UnsafeBufferPointer(start: f[0], count: count) }
        else if let i = pcm.int16ChannelData { samples += UnsafeBufferPointer(start: i[0], count: count).map { Float($0) / 32768 } }
        else if let i = pcm.int32ChannelData { samples += UnsafeBufferPointer(start: i[0], count: count).map { Float($0) / 2_147_483_648 } }
        else { print("  unknown samples \(pcm.format)") }
    }
    func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) { lock.lock(); finished = true; lock.unlock() }
    func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel u: AVSpeechUtterance) { lock.lock(); cancelled = true; lock.unlock() }
}

func save(_ samples: [Float], _ rate: Double, _ name: String) {
    var data = Data()
    func add<T: FixedWidthInteger>(_ v: T) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
    data.append(contentsOf: "RIFF".utf8); add(UInt32(36 + samples.count * 2)); data.append(contentsOf: "WAVEfmt ".utf8)
    add(UInt32(16)); add(UInt16(1)); add(UInt16(1)); add(UInt32(rate)); add(UInt32(rate * 2)); add(UInt16(2)); add(UInt16(16))
    data.append(contentsOf: "data".utf8); add(UInt32(samples.count * 2))
    for s in samples { add(Int16(max(-1, min(1, s)) * 32767)) }
    try! data.write(to: out.appendingPathComponent(name + ".wav"))
}

let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.lowercased().hasPrefix("hr") }
print("voices:", voices.map { "\($0.name) \($0.identifier) quality \($0.quality.rawValue)" })
guard let voice = voices.first ?? AVSpeechSynthesisVoice(language: "hr-HR") else { print("no Croatian voice"); exit(0) }

let synthesizer = AVSpeechSynthesizer()
func render(_ utterance: AVSpeechUtterance, _ name: String) {
    let taker = Taker()
    synthesizer.delegate = taker
    synthesizer.write(utterance) { taker.take($0) }
    let limit = Date().addingTimeInterval(20)
    while Date() < limit {
        RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.005))
        taker.lock.lock(); let done = taker.empty || taker.finished || taker.cancelled; taker.lock.unlock()
        if done { break }
    }
    let ended = Date().timeIntervalSince(taker.start)
    RunLoop.main.run(until: Date().addingTimeInterval(0.15))
    let peak = taker.samples.map(abs).max() ?? 0
    print(String(format: "%@: %.2f s of speech, %d buffers, first after %.3f s, last after %.3f s, ended after %.3f s, peak %.3f, empty %@, didFinish %@, on %@ thread, %@",
                 name, Double(taker.samples.count) / max(taker.rate, 1), taker.buffers, taker.first, taker.last, ended, peak,
                 "\(taker.empty)", "\(taker.finished)", taker.thread, taker.format))
    if !taker.samples.isEmpty { save(taker.samples, taker.rate, name) }
}

func plain(_ text: String, volume: Float = 1, slow: Bool = false) -> AVSpeechUtterance {
    let u = AVSpeechUtterance(string: text)
    u.voice = voice
    u.rate = AVSpeechUtteranceDefaultSpeechRate * (slow ? 0.7 : 0.95)
    u.volume = volume
    return u
}

for (name, text) in lines { render(plain(text), name) }
render(plain(lines[2].1, slow: true), "slow-c")
render(plain(lines[2].1, volume: 0.5), "half-c")
render(plain(lines[2].1, volume: 2), "double-c")
for (name, loud) in [("ssml", "+0dB"), ("ssml6", "+6dB"), ("ssmlx", "x-loud")] {
    let text = "<speak version=\"1.0\" xmlns=\"http://www.w3.org/2001/10/synthesis\" xml:lang=\"hr-HR\"><prosody volume=\"\(loud)\">\(lines[2].1)</prosody></speak>"
    guard let u = AVSpeechUtterance(ssmlRepresentation: text) else { print("no SSML"); continue }
    u.voice = voice
    render(u, "\(name)-c")
}
// A second one while the first is still being written, as when you tap quickly.
do {
    let one = Taker(), two = Taker()
    synthesizer.delegate = nil
    synthesizer.write(plain(lines[8].1)) { one.take($0) }
    synthesizer.write(plain(lines[0].1)) { two.take($0) }
    RunLoop.main.run(until: Date().addingTimeInterval(3))
    print("two at once: first \(one.samples.count) samples, empty \(one.empty); second \(two.samples.count) samples, empty \(two.empty)")
    let three = Taker()
    synthesizer.write(plain(lines[8].1)) { three.take($0) }
    let stopped = synthesizer.stopSpeaking(at: .immediate)
    let four = Taker()
    synthesizer.write(plain(lines[0].1)) { four.take($0) }
    RunLoop.main.run(until: Date().addingTimeInterval(3))
    print("stopped \(stopped): third \(three.samples.count) samples, empty \(three.empty); fourth \(four.samples.count) samples, empty \(four.empty)")
}
