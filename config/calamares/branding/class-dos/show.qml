import QtQuick 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    width: 800
    height: 460
    color: "#121728"

    property int currentSlide: 0
    property var slides: [
        {
            index: "01",
            tag: "SISTEM OPERASI PRAKTIKUM",
            title: "Selamat Datang di Class DOS",
            body: "Distribusi Linux berbasis Ubuntu 24.04 dan KDE Plasma 5.27 yang dirancang ringkas, cepat, dan konsisten untuk lingkungan praktikum serta pengembangan web modern.",
            meta: "Class DOS 1.0.0 (Ijen)  •  Desktop KDE Plasma"
        },
        {
            index: "02",
            tag: "LINGKUNGAN WEB LURING",
            title: "Stack Pengembangan Siap Pakai",
            body: "Terpasang Apache2 2.4.58 (:80), MariaDB 10.11.14 (:3306), PHP 8.3.6, Node.js v20.20.2, Vite, Python 3.12.3, serta Konsole Zsh + tmux dengan starter project di ~/workspace/classdos-web.",
            meta: "Siap bekerja secara luring tanpa konfigurasi ulang"
        },
        {
            index: "03",
            tag: "TIM PENGEMBANG",
            title: "TRPL 1D — Kelompok 4",
            body: "Dikembangkan oleh Mauladana Habibie, Ahmad Dwi Alfin Husydan, Delima Ullaya Wardani, Nazila Dwi Aulia Wulansari, dan Tiva Oya Anggraini.",
            meta: "Tim ClassDOS  •  Politeknik Negeri Banyuwangi"
        }
    ]

    function onActivate() {
        slideTimer.start()
    }

    function onLeave() {
        slideTimer.stop()
    }

    Timer {
        id: slideTimer
        interval: 6500
        repeat: true
        running: true
        onTriggered: root.currentSlide = (root.currentSlide + 1) % root.slides.length
    }

    // Subtle mountain photo backdrop
    Image {
        anchors.fill: parent
        source: "wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.24
        smooth: true
    }

    // Dark slate scrim
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(18/255, 23/255, 40/255, 0.72)
    }

    // Centered dark slate card
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 660)
        height: Math.min(parent.height - 64, 340)
        radius: 12
        color: Qt.rgba(24/255, 29/255, 50/255, 0.92)
        border.color: "#35415e"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 32
            spacing: 16

            // Header row: DOS monogram + slide index
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Image {
                    source: "dos-white.png"
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 42
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                Column {
                    spacing: 2
                    Text {
                        text: "Class DOS"
                        color: "#F5F3F8"
                        font.family: "DejaVu Sans"
                        font.pixelSize: 15
                        font.bold: true
                    }
                    Text {
                        text: "1.0.0 (Ijen)"
                        color: "#8E96B2"
                        font.family: "DejaVu Sans"
                        font.pixelSize: 11
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    radius: 6
                    color: "#1e243d"
                    border.color: "#35415e"
                    border.width: 1
                    implicitWidth: idxText.implicitWidth + 18
                    implicitHeight: 26

                    Text {
                        id: idxText
                        anchors.centerIn: parent
                        text: root.slides[root.currentSlide].index + " / 03"
                        color: "#C85B7B"
                        font.family: "DejaVu Sans Mono"
                        font.pixelSize: 11
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#2b3350"
            }

            // Slide content
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Text {
                    text: root.slides[root.currentSlide].tag
                    color: "#8A92E6"
                    font.family: "DejaVu Sans"
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Text {
                    Layout.fillWidth: true
                    text: root.slides[root.currentSlide].title
                    color: "#F5F3F8"
                    font.family: "DejaVu Sans"
                    font.pixelSize: 22
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    text: root.slides[root.currentSlide].body
                    color: "#C4C9DF"
                    font.family: "DejaVu Sans"
                    font.pixelSize: 13
                    lineHeight: 1.45
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }

                // Footer row: meta + interactive slide indicators
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.slides[root.currentSlide].meta
                        color: "#8E96B2"
                        font.family: "DejaVu Sans"
                        font.pixelSize: 11
                    }

                    Item { Layout.fillWidth: true }

                    Row {
                        spacing: 6
                        Repeater {
                            model: root.slides.length
                            Rectangle {
                                width: index === root.currentSlide ? 24 : 8
                                height: 6
                                radius: 3
                                color: index === root.currentSlide ? "#5F67BB" : "#35415e"
                                Behavior on width { NumberAnimation { duration: 180 } }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.currentSlide = index
                                        slideTimer.restart()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
