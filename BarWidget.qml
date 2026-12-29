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
  readonly property string version: "0.4.0"
  property bool dragging: false
  property bool editFirst: true
  FileView {
    id: preference
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/snipdeck-edit-first"
    watchChanges: true
    atomicWrites: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.editFirst = text().trim() !== "off"
    onLoadFailed: root.editFirst = true
    onSaved: root.editFirst = text().trim() !== "off"
    onSaveFailed: {
      root.feedback = "saveError"
      reset.restart()
      reload()
    }
  }
  property bool opened: false
  property string directory: Quickshell.env("OMASNAP_SCREENSHOT_DIR") || Quickshell.env("HOME") + "/Pictures/Screenshots"
  property string feedback: ""
  property string pendingPath: ""
  function close() { if (dragging) return; opened = false; feedback = ""; pendingPath = "" }
  function trash(path) {
    if (!opened || remover.running || !path || pendingPath !== path) return
    pendingPath = ""
    remover.command = ["gio", "trash", "--", path]
    remover.running = true
  }
  Process {
    id: remover
    onExited: (code, status) => {
      root.feedback = code === 0 ? "trashed" : "trashError"
      reset.restart()
    }
  }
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
    implicitWidth: Style.space(32)
    implicitHeight: Style.space(32)
    horizontalPadding: 0
    verticalPadding: 0
    iconSize: Style.space(16)
    Accessible.name: tooltipText
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    // Release the popup grab and empty its input mask during the native
    // drag. Keep the Wayland source mapped until the receiver finishes.
    open: root.opened && !root.dragging
    visible: root.opened || root.dragging
    triggerMode: root.dragging ? "hover" : "click"
    contentWidth: popup.fittedContentWidth(Style.space(376))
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
        Action { iconText: "󰉋"; tooltipText: strings.t("folder"); onClicked: root.launch(["xdg-open", root.directory]) }
        Button { foreground: Commons.Color.popups.text; iconText: "󰐕"; text: strings.t("new"); selected: true; onClicked: root.capture() }
      }
      RowLayout {
        width: parent.width
        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: strings.t("immediate")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
        ToggleSwitch {
          foreground: Commons.Color.popups.text
          checked: root.editFirst
          Accessible.name: strings.t("immediate")
          onToggled: {
            root.editFirst = !root.editFirst
            preference.setText(root.editFirst ? "on\n" : "off\n")
          }
        }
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
        readonly property real rowHeight: Style.space(64)
        height: Math.min(count, 5) * rowHeight
        onCountChanged: root.pendingPath = ""
        onMovementStarted: root.pendingPath = ""
        clip: true
        model: FolderListModel {
          folder: "file://" + root.directory.split("/").map(encodeURIComponent).join("/")
          showDirs: false
          showOnlyReadable: true
          nameFilters: ["*.png", "*.PNG"]
          sortField: FolderListModel.Time
          sortReversed: false
        }
        delegate: Item {
          id: shot
          required property string filePath
          required property double fileSize
          required property url fileUrl
          required property date fileModified
          required property int index
          readonly property bool confirming: root.pendingPath === filePath
          width: shots.width
          height: shots.rowHeight
          Rectangle {
            width: parent.width
            height: 1
            color: Qt.alpha(Commons.Color.popups.text, 0.12)
          }
          RowLayout {
            anchors.fill: parent
            spacing: Style.space(10)
            Image {
              id: thumb
              Layout.preferredWidth: Style.space(84)
              Layout.preferredHeight: Style.space(50)
              sourceSize: Qt.size(200, 120)
              fillMode: Image.PreserveAspectFit
              asynchronous: true
              cache: false
              source: root.opened ? shot.fileUrl : ""
            }
            Column {
              Layout.fillWidth: true
              spacing: Style.space(3)
              Text {
                textFormat: Text.PlainText
                text: shot.fileModified.toLocaleTimeString(Qt.locale(strings.language), "HH:mm:ss")
                color: Commons.Color.popups.text
                font.family: Style.font.family
                font.pixelSize: Style.font.body
                font.bold: true
              }
              Text {
                textFormat: Text.PlainText
                text: shot.fileModified.toLocaleDateString(Qt.locale(strings.language), Locale.ShortFormat)
                color: Qt.alpha(Commons.Color.popups.text, 0.75)
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
              }
            }
            Row {
              visible: !shot.confirming
              spacing: Style.space(2)
              Action {
                iconText: "󰏫"
                tooltipText: strings.t("edit")
                onClicked: root.launch([Quickshell.env("HOME") + "/.local/bin/snipdeck-editor", "--file", shot.filePath])
              }
              Action {
                iconText: "󰆏"
                tooltipText: strings.t("copy")
                enabled: !copier.running
                onClicked: {
                  copier.command = ["sh", "-c", 'exec wl-copy --type image/png < "$1"', "snipdeck", shot.filePath]
                  copier.running = true
                }
              }
              Action {
                iconText: "󰏌"
                tooltipText: strings.t("open")
                onClicked: root.launch(["xdg-open", shot.filePath])
              }
              Action {
                iconText: "󰆴"
                tooltipText: strings.t("trash")
                foreground: hot ? Commons.Color.urgent : Commons.Color.popups.text
                enabled: !remover.running
                onClicked: root.pendingPath = shot.filePath
              }
            }
            Row {
              visible: shot.confirming
              spacing: Style.space(4)
              Button {
                text: strings.t("confirm")
                iconText: "󰆴"
                foreground: Commons.Color.popups.text
                accent: Commons.Color.urgent
                selected: true
                onClicked: root.trash(shot.filePath)
              }
              Action {
                iconText: "󰅖"
                tooltipText: strings.t("cancel")
                onClicked: root.pendingPath = ""
              }
            }
          }
          FileView {
            id: png
            preload: true
            printErrors: false
            path: root.opened && (share.containsMouse || share.pressed || root.dragging && share.started)
                  && shot.fileSize <= 16777216 ? shot.filePath : ""
          }
          MouseArea {
            id: share
            width: Math.min(parent.width * 0.53, Style.space(175))
            height: parent.height
            enabled: !shot.confirming
            hoverEnabled: true
            preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property point origin
            property bool started: false
            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction
            Drag.proposedAction: Qt.CopyAction
            Drag.mimeData: {
              const payload = { "text/uri-list": "file://" + shot.filePath.split("/").map(encodeURIComponent).join("/") + "\r\n" }
              // Terminals may only accept plain text. Never paste a line break.
              const path = shot.filePath
              if (!/[\x00-\x1f\x7f]/.test(path)) {
                const arg = /^[a-zA-Z0-9_./-]+$/.test(path) ? path : "'" + path.replace(/'/g, "'\\''") + "'"
                payload["text/plain;charset=utf-8"] = arg
                payload["text/plain"] = arg
              }
              if (png.path && png.loaded) payload["image/png"] = png.data()
              return payload
            }
            Drag.imageSource: thumb.source
            Drag.imageSourceSize: Qt.size(108, 72)
            Drag.hotSpot: Qt.point(10, 10)
            onPressed: mouse => {
              origin = Qt.point(mouse.x, mouse.y)
              started = false
            }
            onPositionChanged: mouse => {
              if (!pressed || started || Math.hypot(mouse.x - origin.x, mouse.y - origin.y) < 6) return
              started = true
              root.dragging = true
              Drag.active = true
            }
            Drag.onDragFinished: action => {
              root.dragging = false
              if (action === Qt.CopyAction) root.close()
            }
            onClicked: if (!started) root.launch(["xdg-open", shot.filePath])
          }
        }
      }
      RowLayout {
        width: parent.width
        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: shots.count ? strings.t("drag") : ""
          color: Commons.Color.popups.text
          opacity: 0.75
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }
        Text {
          textFormat: Text.PlainText
          text: "v" + root.version
          color: Commons.Color.popups.text
          opacity: 0.5
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }
      }
    }
  }
}
