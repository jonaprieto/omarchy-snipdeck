pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "jonaprieto.snipdeck"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  property bool opened: false
  property string directory: Quickshell.env("OMASNAP_SCREENSHOT_DIR") || Quickshell.env("HOME") + "/Pictures/Screenshots"
  property string feedback: ""
  function close() { opened = false; feedback = "" }
  function launch(args) {
    close()
    Quickshell.execDetached(args)
  }
  function capture() { launch([Quickshell.env("HOME") + "/.local/bin/snipdeck"]) }
  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: copier
    onExited: (code, status) => {
      root.feedback = code === 0 ? "copied" : "error"
      reset.restart()
    }
  }
  Timer { id: reset; interval: 2200; onTriggered: root.feedback = "" }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰄀"
    tooltipText: "Snipdeck"
    onPressed: mouseButton => {
      if (mouseButton === Qt.RightButton) root.capture()
      else if (root.opened) root.close()
      else root.opened = true
    }
  }

  component Action: Button {
    foreground: Commons.Color.popups.text
    bordered: true
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.opened
    contentWidth: popup.fittedContentWidth(Style.space(410))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(10)
      RowLayout {
        width: parent.width
        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: root.feedback ? strings.t(root.feedback) : "Snipdeck"
          elide: Text.ElideRight
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          font.bold: true
        }
        Action { text: strings.t("folder"); onClicked: root.launch(["xdg-open", root.directory]) }
        Action { text: strings.t("new"); selected: true; onClicked: root.capture() }
      }
      Text {
        visible: shots.count === 0
        textFormat: Text.PlainText
        text: strings.t("empty")
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        color: Commons.Color.popups.text
      }
      ListView {
        id: shots
        width: parent.width
        height: Math.min(count, 5) * Style.space(90)
        clip: true
        model: FolderListModel {
          folder: "file://" + root.directory.split("/").map(encodeURIComponent).join("/")
          showDirs: false
          showOnlyReadable: true
          nameFilters: ["*.png", "*.PNG"]
          sortField: FolderListModel.Time
          sortReversed: false
        }
        delegate: RowLayout {
          id: shot
          required property string filePath
          required property url fileUrl
          required property date fileModified
          width: shots.width
          height: Style.space(90)
          spacing: Style.space(12)
          Image {
            Layout.preferredWidth: Style.space(116)
            Layout.preferredHeight: Style.space(76)
            sourceSize: Qt.size(232, 152)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            cache: false
            source: root.opened ? shot.fileUrl : ""
            TapHandler { onTapped: root.launch(["xdg-open", shot.filePath]) }
          }
          Column {
            Layout.fillWidth: true
            spacing: Style.space(5)
            Text {
              textFormat: Text.PlainText
              text: shot.fileModified.toLocaleString(Qt.locale(strings.language), Locale.ShortFormat)
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
            }
            Row {
              spacing: Style.space(5)
              Action {
                text: strings.t("edit")
                onClicked: root.launch(["omasnap", "--file", shot.filePath])
              }
              Action {
                text: strings.t("copy")
                enabled: !copier.running
                onClicked: {
                  // The filename is a separate argument, never shell source.
                  copier.command = ["sh", "-c", 'exec wl-copy --type image/png < "$1"', "snipdeck", shot.filePath]
                  copier.running = true
                }
              }
              Action { text: strings.t("open"); onClicked: root.launch(["xdg-open", shot.filePath]) }
            }
          }
        }
      }
    }
  }
}
