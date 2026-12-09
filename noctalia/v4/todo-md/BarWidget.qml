import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Services.UI
import qs.Widgets

// A checklist icon and the number of open top-level items in Today.
Item {
  id: root

  required property var pluginApi
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property var main: pluginApi.mainInstance
  readonly property string screenName: screen ? screen.name : ""
  readonly property bool isVertical: ["left", "right"].includes(Settings.getBarPositionForScreen(screenName))
  readonly property real capsuleHeight: Style.getCapsuleHeightForScreen(screenName)
  readonly property bool failed: main !== null && main.file.kind === "failed"

  implicitWidth: isVertical ? capsuleHeight : Math.round(content.implicitWidth + Style.margin2M)
  implicitHeight: isVertical ? Math.round(content.implicitHeight + Style.margin2M) : capsuleHeight

  Rectangle {
    anchors.fill: parent
    radius: Style.radiusM
    color: Style.capsuleColor
    border.color: Style.capsuleBorderColor
    border.width: Style.capsuleBorderWidth

    GridLayout {
      id: content
      anchors.centerIn: parent
      columns: root.isVertical ? 1 : 2
      columnSpacing: Style.marginS
      rowSpacing: 0

      NIcon {
        Layout.alignment: Qt.AlignCenter
        icon: "checklist"
        pointSize: Style.toOdd(root.capsuleHeight * 0.48)
        applyUiScale: false
        color: root.failed ? Color.mError : Color.mPrimary
      }

      NText {
        Layout.alignment: Qt.AlignCenter
        text: root.failed ? "!" : root.main ? root.main.openToday : ""
        pointSize: Style.getBarFontSizeForScreen(root.screenName)
        applyUiScale: false
        color: root.failed ? Color.mError : Color.mOnSurface
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      TooltipService.hide();
      root.pluginApi.togglePanel(root.screen, root);
    }
  }
}
