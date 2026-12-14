import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.components 3.0 as PlasmaComponents3

Rectangle {
    id: hbtn
    property string iconUrl
    property string tooltipText: ""
    property bool destructive: false
    signal clicked()

    Layout.preferredWidth: 30
    Layout.preferredHeight: 30
    implicitWidth: 30
    implicitHeight: 30
    radius: 15
    color: hma.containsMouse
           ? (hbtn.destructive ? Qt.rgba(0.85, 0.28, 0.38, 0.28) : Qt.rgba(1, 1, 1, 0.13))
           : "transparent"
    Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

    Image {
        anchors.centerIn: parent
        width: 15
        height: 15
        source: hbtn.iconUrl
        sourceSize: Qt.size(30, 30)
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: hma.containsMouse ? 1.0 : 0.78
        Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: hma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: hbtn.clicked()
    }

    PlasmaComponents3.ToolTip {
        y: hbtn.height + 6
        visible: hma.containsMouse && hbtn.tooltipText.length > 0
        text: hbtn.tooltipText
        delay: 450
    }
}
