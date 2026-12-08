import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Packs.js" as Packs

// Bar button for Key Sounds: left click opens the settings, right click
// turns the sounds on or off.
BarWidget {
  id: root
  moduleName: "lu.keysounds"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property var service: null
  readonly property bool soundsOn: service ? service.soundsOn : false

  property bool popupOpen: false
  function close() { popupOpen = false }

  // The service can load after the bar does, so look again until it is there.
  function findService() {
    var host = bar && bar.shell ? bar.shell : null
    service = host && typeof host.serviceFor === "function" ? host.serviceFor(moduleName) : null
  }
  onBarChanged: findService()

  Timer {
    interval: 1000
    repeat: true
    running: !root.service && !!root.bar
    onTriggered: root.findService()
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.soundsOn ? "\u{F030C}" : "\u{F0E4B}"
    tooltipText: root.soundsOn
      ? strings.t("tooltip.on").arg(Packs.find(root.service.pack).name)
      : strings.t("tooltip.off")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        if (root.service) root.service.setSoundsOn(!root.soundsOn)
      } else {
        root.popupOpen = !root.popupOpen
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(340))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    SettingsCard {
      id: column
      width: parent.width
      service: root.service
    }
  }
}
