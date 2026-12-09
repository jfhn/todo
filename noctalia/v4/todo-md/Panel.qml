import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services.UI
import qs.Widgets
import "outline.js" as Outline

Item {
  id: root

  required property var pluginApi

  readonly property var main: pluginApi.mainInstance
  property int tab: 0
  onTabChanged: cursor = -1
  readonly property var section: main.sections[tab] ?? null
  readonly property var rows: section === null ? [] : Outline.rows(section.items, main.collapsed, section.title, 0)
  readonly property real indentWidth: 20 * Style.uiScaleRatio

  property real contentPreferredWidth: 440 * Style.uiScaleRatio
  property real contentPreferredHeight: column.implicitHeight + Style.margin2L
  property bool allowAttach: true

  // The row the keys act on. It stays -1 until the first key press, so a mouse user sees no cursor.
  property int cursor: -1
  onRowsChanged: cursor = Math.min(cursor, rows.length - 1)
  onCursorChanged: {
    const item = rowRepeater.itemAt(cursor);
    if (item === null)
      return;
    if (item.y < list.contentY)
      list.contentY = item.y;
    else if (item.y + item.height > list.contentY + list.height)
      list.contentY = item.y + item.height - list.height;
  }

  focus: true
  Component.onCompleted: forceActiveFocus()
  Keys.onPressed: event => {
    const row = rows[cursor] ?? null;
    switch (event.key) {
    case Qt.Key_Down:
    case Qt.Key_J:
      cursor = Math.min(cursor + 1, rows.length - 1);
      break;
    case Qt.Key_Up:
    case Qt.Key_K:
      cursor = Math.max(cursor - 1, Math.min(0, rows.length - 1));
      break;
    case Qt.Key_Left:
    case Qt.Key_H:
      if (row !== null && row.hasChildren && !row.collapsed)
        main.toggleCollapsed(row.key);
      break;
    case Qt.Key_Right:
    case Qt.Key_L:
      if (row !== null && row.collapsed)
        main.toggleCollapsed(row.key);
      break;
    case Qt.Key_Space:
    case Qt.Key_Return:
    case Qt.Key_Enter:
      if (row !== null)
        main.toggle(row.line);
      break;
    case Qt.Key_Tab:
    case Qt.Key_Backtab:
      tab = (tab + (event.key === Qt.Key_Tab ? 1 : 2)) % 3;
      cursor = Math.min(0, rows.length - 1);
      break;
    default:
      return;
    }
    event.accepted = true;
  }

  ColumnLayout {
    id: column
    anchors.fill: parent
    anchors.margins: Style.marginL
    spacing: Style.marginM

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.marginS

      NTabBar {
        Layout.fillWidth: true
        distributeEvenly: true

        Repeater {
          model: ["Today", "Week", "Month"]

          NTabButton {
            required property string modelData
            required property int index
            text: modelData
            tabIndex: index
            checked: root.tab === index
            onClicked: root.tab = index
          }
        }
      }

      NIconButton {
        icon: "pencil"
        tooltipText: "Edit " + root.main.path
        onClicked: {
          root.main.openInEditor();
          root.pluginApi.closePanel(root.pluginApi.panelOpenScreen);
        }
      }

      NIconButton {
        icon: "settings"
        tooltipText: "Settings"
        onClicked: {
          const screen = root.pluginApi.panelOpenScreen;
          root.pluginApi.closePanel(screen);
          BarService.openPluginSettings(screen, root.pluginApi.manifest);
        }
      }
    }

    NText {
      Layout.fillWidth: true
      visible: root.main.file.kind !== "ready" || root.rows.length === 0
      text: {
        switch (root.main.file.kind) {
        case "loading":
          return "Reading " + root.main.path + "…";
        case "failed":
          return "Cannot read " + root.main.path + ": " + root.main.file.error;
        case "ready":
          return "Nothing here.";
        }
        throw new Error("Unknown TODO file state: " + root.main.file.kind);
      }
      wrapMode: Text.Wrap
      color: root.main.file.kind === "failed" ? Color.mError : Color.mOnSurfaceVariant
    }

    Flickable {
      id: list
      Layout.fillWidth: true
      Layout.preferredHeight: Math.min(rowColumn.implicitHeight, 560 * Style.uiScaleRatio)
      visible: root.rows.length > 0
      contentHeight: rowColumn.implicitHeight
      boundsBehavior: Flickable.StopAtBounds
      clip: true

      ColumnLayout {
        id: rowColumn
        width: list.width
        spacing: Style.marginXS

        Repeater {
          id: rowRepeater
          model: root.rows

          RowLayout {
            id: row
            required property var modelData
            required property int index
            Layout.fillWidth: true
            Layout.leftMargin: modelData.depth * root.indentWidth
            spacing: Style.marginS

            NIcon {
              Layout.alignment: Qt.AlignTop
              Layout.preferredWidth: root.indentWidth
              icon: row.modelData.collapsed ? "chevron-right" : "chevron-down"
              opacity: row.modelData.hasChildren ? 1 : 0
              color: Color.mOnSurfaceVariant

              MouseArea {
                anchors.fill: parent
                enabled: row.modelData.hasChildren
                cursorShape: Qt.PointingHandCursor
                onClicked: root.main.toggleCollapsed(row.modelData.key)
              }
            }

            Item {
              Layout.fillWidth: true
              implicitHeight: entry.implicitHeight

              Rectangle {
                anchors.fill: parent
                anchors.leftMargin: -Style.marginXS
                anchors.rightMargin: -Style.marginXS
                visible: row.index === root.cursor
                radius: Style.radiusXS
                color: Color.mSurfaceVariant
              }

              RowLayout {
                id: entry
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: Style.marginS

                NIcon {
                  Layout.alignment: Qt.AlignTop
                  icon: row.modelData.done ? "square-check" : "square"
                  color: row.modelData.done ? Color.mOnSurfaceVariant : Color.mPrimary
                }

                NText {
                  Layout.fillWidth: true
                  text: row.modelData.text
                  wrapMode: Text.Wrap
                  font.strikeout: row.modelData.done
                  color: row.modelData.done ? Color.mOnSurfaceVariant : Color.mOnSurface
                }
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.main.toggle(row.modelData.line)
              }
            }
          }
        }
      }
    }
  }
}
