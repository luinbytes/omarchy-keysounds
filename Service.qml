import QtQuick
import QtQml.Models
import QtMultimedia
import Quickshell
import Quickshell.Io
import qs.Commons
import "Packs.js" as Packs

// Plays one sample per pulse. A pulse says only "a key went down" or "a key
// came up"; nothing here ever learns which key. Pulses come from pulse.py and
// from `omarchy-shell lu.keysounds pulse`.
Item {
  id: root

  // Injected by omarchy-shell.
  property var shell: null

  readonly property bool soundsOn: conf.on
  readonly property string pack: Packs.find(conf.pack).id
  readonly property real volume: Math.max(0, Math.min(1, conf.volume))
  // Cubic, as PulseAudio maps its slider: equal slider steps sound like equal loudness steps.
  readonly property real gain: volume * volume * volume
  readonly property bool releaseSounds: conf.release
  // The helper found keyboards but may not read any of them.
  property bool denied: false

  function setSoundsOn(value) { conf.on = value }
  function setPack(id) { conf.pack = Packs.find(id).id }
  function setVolume(value) { conf.volume = Math.round(Math.max(0, Math.min(1, value)) * 100) / 100 }
  function setReleaseSounds(value) { conf.release = value }

  property int lastVoice: 0

  function pulse(up) {
    if (!soundsOn || (up && !releaseSounds)) return
    play(up ? upVoices : downVoices)
  }

  // One or two voices on from the last, so the same sample never plays twice
  // running (see Packs.voices).
  function play(voices) {
    var count = voices.count
    if (count === 0) return
    lastVoice = (lastVoice + 1 + Math.floor(Math.random() * 2)) % count
    voices.objectAt(lastVoice).play()
  }

  // Heard when a setting changes, so each choice can be judged by ear.
  function preview() {
    play(downVoices)
  }

  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/lu.keysounds.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onAdapterUpdated: writeAdapter()

    JsonAdapter {
      id: conf
      property bool on: true
      property string pack: "mxbrown"
      property real volume: 0.6
      property bool release: true
    }
  }

  Instantiator {
    id: downVoices
    model: root.soundsOn ? Packs.voices(root.pack, "down") : []
    delegate: SoundEffect {
      required property string modelData
      source: Qt.resolvedUrl("sounds/" + modelData)
      volume: root.gain
    }
  }

  Instantiator {
    id: upVoices
    model: root.soundsOn && root.releaseSounds ? Packs.voices(root.pack, "up") : []
    delegate: SoundEffect {
      required property string modelData
      source: Qt.resolvedUrl("sounds/" + modelData)
      // A release is quieter than a press on a real board.
      volume: root.gain * 0.7
    }
  }

  // Runs only while sounds are on. Started again if it dies, unless it keeps
  // dying at once (no python3), which would only respawn it forever.
  property real startedAt: 0
  property int quickExits: 0

  onSoundsOnChanged: {
    quickExits = 0
    helper.running = soundsOn
  }
  Component.onCompleted: helper.running = soundsOn

  Process {
    id: helper
    command: ["python3", "-I", Qt.resolvedUrl("pulse.py").toString().replace(/^file:\/\//, "")]
    onRunningChanged: if (running) root.startedAt = Date.now()
    onExited: {
      root.quickExits = Date.now() - root.startedAt < 1000 ? root.quickExits + 1 : 0
      if (root.soundsOn && root.quickExits < 5) restart.start()
    }
    stdout: SplitParser {
      onRead: function(line) {
        if (line === "d") root.pulse(false)
        else if (line === "u") root.pulse(true)
        else if (line === "denied") root.denied = true
        else if (line === "ok") root.denied = false
      }
    }
  }

  Timer {
    id: restart
    interval: 2000
    onTriggered: if (root.soundsOn) helper.running = true
  }

  ShellIpc {
    target: "lu.keysounds"

    function pulse(): void { root.pulse(false) }
    function release(): void { root.pulse(true) }
    function toggle(): void { root.setSoundsOn(!root.soundsOn) }
  }

  Component.onDestruction: {
    restart.stop()
    helper.running = false
  }
}
