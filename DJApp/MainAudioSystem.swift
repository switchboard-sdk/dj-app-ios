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

    init() {
        guard let path = Bundle.main.path(forResource: "AudioGraph", ofType: "json"),
              let json = try? String(contentsOfFile: path),
              let data = json.data(using: .utf8),
              let config = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { fatalError("AudioGraph.json missing or invalid") }

        let result = Switchboard.createEngine(withConfig: config)
        engineID = result.value! as String

        Switchboard.setValue("playerA", property: "isLoopingEnabled", value: true)
        Switchboard.setValue("playerB", property: "isLoopingEnabled", value: true)
        Switchboard.callAction(withObjectID: "playerA", actionName: "setNodeToSyncWith",
                               params: ["nodeID": "playerB"])

        Switchboard.callAction(withObjectID: engineID, actionName: "start", params: nil)
    }

    func start() {
        Switchboard.callAction(withObjectID: engineID, actionName: "start", params: nil)
    }

    func stop() {
        Switchboard.callAction(withObjectID: engineID, actionName: "stop", params: nil)
    }

    func pausePlayback() {
        Switchboard.callAction(withObjectID: engineID, actionName: "stop", params: nil)
        Switchboard.callAction(withObjectID: "playerA", actionName: "pause", params: nil)
        Switchboard.callAction(withObjectID: "playerB", actionName: "pause", params: nil)
    }

    func startPlayback() {
        let isMasterA = Switchboard.getValue("playerA", property: "isMaster") as? Bool ?? true
        if isMasterA {
            Switchboard.callAction(withObjectID: "playerA", actionName: "play", params: nil)
            Switchboard.callAction(withObjectID: "playerB", actionName: "playSynchronized", params: nil)
        } else {
            Switchboard.callAction(withObjectID: "playerA", actionName: "playSynchronized", params: nil)
            Switchboard.callAction(withObjectID: "playerB", actionName: "play", params: nil)
        }
        Switchboard.callAction(withObjectID: engineID, actionName: "start", params: nil)
    }

    func loadA(path: String) {
        Switchboard.callAction(withObjectID: "playerA", actionName: "load", params: ["path": path])
    }

    func loadB(path: String) {
        Switchboard.callAction(withObjectID: "playerB", actionName: "load", params: ["path": path])
    }

    func setBeatGridInformationA(originalBPM: Double, firstBeatMs: Double) {
        Switchboard.callAction(withObjectID: "playerA", actionName: "setBeatGridInformation",
                               params: ["originalBPM": originalBPM, "firstBeatMs": firstBeatMs])
    }

    func setBeatGridInformationB(originalBPM: Double, firstBeatMs: Double) {
        Switchboard.callAction(withObjectID: "playerB", actionName: "setBeatGridInformation",
                               params: ["originalBPM": originalBPM, "firstBeatMs": firstBeatMs])
    }

    func isPlaying() -> Bool {
        let a = Switchboard.getValue("playerA", property: "isPlaying") as? Bool ?? false
        let b = Switchboard.getValue("playerB", property: "isPlaying") as? Bool ?? false
        return a || b
    }

    func setCrossfader(value: Float, volumeA: Float, volumeB: Float) {
        let gainA = volumeA * cosf(Float.pi / 2 * value)
        let gainB = volumeB * cosf(Float.pi / 2 * (1 - value))
        Switchboard.setValue("gainA", property: "gain", value: gainA)
        Switchboard.setValue("gainB", property: "gain", value: gainB)
        Switchboard.setValue("playerA", property: "isMaster", value: value <= 0.5)
    }

    func setPlaybackRateA(rate: Float) {
        Switchboard.setValue("playerA", property: "playbackRate", value: Double(rate))
    }

    func setPlaybackRateB(rate: Float) {
        Switchboard.setValue("playerB", property: "playbackRate", value: Double(rate))
    }

    func setVolumeA(volume: Float) {
        Switchboard.setValue("gainA", property: "gain", value: volume)
    }

    func setVolumeB(volume: Float) {
        Switchboard.setValue("gainB", property: "gain", value: volume)
    }

    func enableFilterA(enable: Bool) {
        Switchboard.setValue("filterA", property: "isEnabled", value: enable)
    }

    func enableFlangerA(enable: Bool) {
        Switchboard.setValue("flangerA", property: "isEnabled", value: enable)
    }

    func enableCompressorA(enable: Bool) {
        Switchboard.setValue("compressorA", property: "isEnabled", value: enable)
    }

    func enableReverbA(enable: Bool) {
        Switchboard.setValue("reverbA", property: "isEnabled", value: enable)
    }

    func enableFilterB(enable: Bool) {
        Switchboard.setValue("filterB", property: "isEnabled", value: enable)
    }

    func enableFlangerB(enable: Bool) {
        Switchboard.setValue("flangerB", property: "isEnabled", value: enable)
    }

    func enableCompressorB(enable: Bool) {
        Switchboard.setValue("compressorB", property: "isEnabled", value: enable)
    }

    func enableReverbB(enable: Bool) {
        Switchboard.setValue("reverbB", property: "isEnabled", value: enable)
    }
}
