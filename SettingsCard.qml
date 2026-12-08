import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Packs.js" as Packs

// The settings shown in the bar widget's popup.
Column {
  id: root

  property var service: null
  readonly property bool soundsOn: service ? service.soundsOn : false

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  spacing: Style.space(10)

  Label {
    text: strings.t("title")
    font.pixelSize: Style.font.subtitle
    font.bold: true
  }

  Label {
    visible: !root.service || root.service.denied
    width: parent.width
    wrapMode: Text.WordWrap
    color: Commons.Color.urgent
    text: strings.t(root.service ? "denied" : "unavailable")
  }

  Toggle {
    width: parent.width
    label: strings.t("enabled")
    checked: root.soundsOn
    foreground: Commons.Color.popups.text
    onClicked: if (root.service) root.service.setSoundsOn(!root.soundsOn)
  }

  Toggle {
    width: parent.width
    label: strings.t("release")
    checked: !!root.service && root.service.releaseSounds
    foreground: Commons.Color.popups.text
    onClicked: if (root.service) root.service.setReleaseSounds(!root.service.releaseSounds)
  }

  Column {
    width: parent.width
    spacing: Style.space(2)

    Item {
      width: parent.width
      height: volumeCaption.height

      Label {
        id: volumeCaption
        text: strings.t("volume")
        font.pixelSize: Style.font.caption
        opacity: 0.6
      }

      Label {
        anchors.right: parent.right
        text: strings.t("volume.percent").arg(Commons.I18n.formatNumber(Math.round(volumeSlider.liveValue * 100)))
        font.pixelSize: Style.font.caption
        opacity: 0.6
      }
    }

    PanelSlider {
      id: volumeSlider
      width: parent.width
      value: root.service ? root.service.volume : 0
      trackColor: Style.selectedFillFor(Commons.Color.popups.text, Commons.Color.accent)
      fillColor: Commons.Color.popups.text
      knobColor: Commons.Color.popups.text
      onReleased: function(value) {
        if (!root.service) return
        root.service.setVolume(value)
        root.service.preview()
      }
    }
  }

  PackGroup { group: "switch" }
  PackGroup { group: "osu" }

  component Label: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  component PackGroup: Column {
    id: group
    property string group: ""
    width: parent.width
    spacing: Style.space(4)

    Label {
      text: strings.t("group." + group.group)
      font.pixelSize: Style.font.caption
      opacity: 0.6
    }

    Grid {
      width: parent.width
      columns: 2
      columnSpacing: Style.space(4)
      rowSpacing: Style.space(2)

      Repeater {
        model: Packs.inGroup(group.group)

        Rectangle {
          id: row
          required property var modelData
          readonly property bool chosen: !!root.service && root.service.pack === modelData.id
          width: (parent.width - parent.columnSpacing) / 2
          height: Style.space(26)
          radius: Style.cornerRadius
          color: chosen || hover.containsMouse
            ? Style.selectedFillFor(Commons.Color.popups.text, Commons.Color.accent) : "transparent"

          Label {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.space(8)
            text: row.modelData.name
            elide: Text.ElideRight
            font.bold: row.chosen
            color: row.chosen ? Commons.Color.accent : Commons.Color.popups.text
          }

          MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              if (!root.service) return
              root.service.setPack(row.modelData.id)
              previewSoon.restart()
            }
          }
        }
      }
    }
  }

  // The new pack's samples load first.
  Timer {
    id: previewSoon
    interval: 120
    onTriggered: if (root.service) root.service.preview()
  }
}
