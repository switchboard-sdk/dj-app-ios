//
//  MainAudioSystem.swift
//  DJApp
//
//  Created by Banto Balazs on 2023. 09. 11..
//

import SwitchboardSDK
import SwitchboardSuperpowered

class MainAudioSystem {
    private var engineID: String!
    private var _isPlaying = false

    init() {
        guard let path = Bundle.main.path(forResource: "AudioGraph", ofType: "json"),
              let json = try? String(contentsOfFile: path),
              let data = json.data(using: .utf8),
              let config = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { fatalError("AudioGraph.json missing or invalid") }

        let result = Switchboard.createEngine(withConfig: config)
        engineID = result.value! as String

        Switchboard.setValue(true, forKey: "isLoopingEnabled", onObject: "playerA")
        Switchboard.setValue(true, forKey: "isLoopingEnabled", onObject: "playerB")
        Switchboard.callAction(withObject: "playerA", actionName: "setNodeToSyncWith",
                               params: ["nodeID": "playerB"])

        Switchboard.callAction(withObject: engineID, actionName: "start", params: nil)
    }

    func start() {
        Switchboard.callAction(withObject: engineID, actionName: "start", params: nil)
    }

    func stop() {
        Switchboard.callAction(withObject: engineID, actionName: "stop", params: nil)
    }

    func pausePlayback() {
        Switchboard.callAction(withObject: "playerA", actionName: "pause", params: nil)
        Switchboard.callAction(withObject: "playerB", actionName: "pause", params: nil)
        _isPlaying = false
    }

    func startPlayback() {
        Switchboard.callAction(withObject: "playerA", actionName: "play", params: nil)
        Switchboard.callAction(withObject: "playerB", actionName: "play", params: nil)
        Switchboard.callAction(withObject: engineID, actionName: "start", params: nil)
        _isPlaying = true
    }

    func loadA(path: String) {
        Switchboard.callAction(withObject: "playerA", actionName: "open", params: ["path": path])
    }

    func loadB(path: String) {
        Switchboard.callAction(withObject: "playerB", actionName: "open", params: ["path": path])
    }

    func setBeatGridInformationA(originalBPM: Double, firstBeatMs: Double) {
        Switchboard.callAction(withObject: "playerA", actionName: "setBeatGridInformation",
                               params: ["originalBPM": originalBPM, "firstBeatMs": firstBeatMs])
    }

    func setBeatGridInformationB(originalBPM: Double, firstBeatMs: Double) {
        Switchboard.callAction(withObject: "playerB", actionName: "setBeatGridInformation",
                               params: ["originalBPM": originalBPM, "firstBeatMs": firstBeatMs])
    }

    func isPlaying() -> Bool {
        return _isPlaying
    }

    func setCrossfader(value: Float, volumeA: Float, volumeB: Float) {
        let gainA = volumeA * cosf(Float.pi / 2 * value)
        let gainB = volumeB * cosf(Float.pi / 2 * (1 - value))
        Switchboard.setValue(gainA, forKey: "gain", onObject: "gainA")
        Switchboard.setValue(gainB, forKey: "gain", onObject: "gainB")
        Switchboard.setValue(value <= 0.5, forKey: "isMaster", onObject: "playerA")
    }

    func setPlaybackRateA(rate: Float) {
        Switchboard.setValue(Double(rate), forKey: "playbackRate", onObject: "playerA")
    }

    func setPlaybackRateB(rate: Float) {
        Switchboard.setValue(Double(rate), forKey: "playbackRate", onObject: "playerB")
    }

    func setVolumeA(volume: Float) {
        Switchboard.setValue(volume, forKey: "gain", onObject: "gainA")
    }

    func setVolumeB(volume: Float) {
        Switchboard.setValue(volume, forKey: "gain", onObject: "gainB")
    }

    func enableFilterA(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "filterA")
    }

    func enableFlangerA(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "flangerA")
    }

    func enableCompressorA(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "compressorA")
    }

    func enableReverbA(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "reverbA")
    }

    func enableFilterB(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "filterB")
    }

    func enableFlangerB(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "flangerB")
    }

    func enableCompressorB(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "compressorB")
    }

    func enableReverbB(enable: Bool) {
        Switchboard.setValue(enable, forKey: "enabled", onObject: "reverbB")
    }

    var playbackRateA: Double { Switchboard.getValueForKey("playbackRate", object: "playerA").value as? Double ?? 1.0 }
    var playbackRateB: Double { Switchboard.getValueForKey("playbackRate", object: "playerB").value as? Double ?? 1.0 }
    var volumeA: Float { Switchboard.getValueForKey("gain", object: "gainA").value as? Float ?? 1.0 }
    var volumeB: Float { Switchboard.getValueForKey("gain", object: "gainB").value as? Float ?? 1.0 }
    var isCompressorAEnabled: Bool { Switchboard.getValueForKey("enabled", object: "compressorA").value as? Bool ?? false }
    var isReverbAEnabled: Bool { Switchboard.getValueForKey("enabled", object: "reverbA").value as? Bool ?? false }
    var isFlangerAEnabled: Bool { Switchboard.getValueForKey("enabled", object: "flangerA").value as? Bool ?? false }
    var isFilterAEnabled: Bool { Switchboard.getValueForKey("enabled", object: "filterA").value as? Bool ?? false }
    var isCompressorBEnabled: Bool { Switchboard.getValueForKey("enabled", object: "compressorB").value as? Bool ?? false }
    var isReverbBEnabled: Bool { Switchboard.getValueForKey("enabled", object: "reverbB").value as? Bool ?? false }
    var isFlangerBEnabled: Bool { Switchboard.getValueForKey("enabled", object: "flangerB").value as? Bool ?? false }
    var isFilterBEnabled: Bool { Switchboard.getValueForKey("enabled", object: "filterB").value as? Bool ?? false }
}
