import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property int activeTab: 0
    property bool notifyBadges: true
    property bool notifySounds: false
    property bool compactDensity: false
    property bool showSavedBanner: false
    property bool checkingStorage: false

    readonly property var tabs: [
        qsTr("Appearance"),
        qsTr("Notifications"),
        qsTr("Storage")
    ]

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            ExpressiveText {
                Layout.fillWidth: true
                text: qsTr("Settings & Navigation Choreography")
                role: "headline"
                mode: "simple"
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
                text: qsTr("Spring-driven segmented tabs paired with NavigationHost directional transitions, opt-in animated theme surfaces, and zero continuous idle motion.")
            }
        }

        // Reusable SegmentedControl with spring-sliding indicator pill
        SegmentedControl {
            id: settingsTabs
            Layout.fillWidth: true
            model: page.tabs
            currentIndex: page.activeTab
            onActivated: function(idx) {
                page.activeTab = idx
                page.showSavedBanner = false
            }
        }

        // View host with directional push/pop transitions
        Surface {
            Layout.fillWidth: true
            tone: "elevated"
            outlined: true
            animateTone: true
            clip: true

            NavigationHost {
                id: navHost
                width: parent.width
                implicitHeight: stack.currentItem ? stack.currentItem.implicitHeight : 160
                transitionKey: page.activeTab
                slideDistance: 20

                StackLayout {
                    id: stack
                    width: parent.width
                    currentIndex: page.activeTab

                    readonly property Item currentItem: children[currentIndex] ? children[currentIndex] : null

                    // Tab 0: Appearance
                    ColumnLayout {
                        spacing: Theme.spaceMd

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Theme & Motion Policy")
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                            StateBadge {
                                text: Theme.dark ? qsTr("Dark") : qsTr("Light")
                                tone: "accent"
                                compact: true
                            }
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Dark color palette (opt-in Surface crossfade)")
                            checked: Theme.dark
                            onToggled: Theme.dark = checked
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Reduced motion accessibility mode")
                            checked: Theme.reducedMotion
                            onToggled: Theme.reducedMotion = checked
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Compact interface density preview")
                            checked: page.compactDensity
                            onToggled: page.compactDensity = checked
                        }

                        Action {
                            text: qsTr("Save Preferences")
                            onClicked: page.showSavedBanner = true
                        }
                    }

                    // Tab 1: Notifications
                    ColumnLayout {
                        spacing: Theme.spaceMd

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Notification Channels")
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                            StateBadge {
                                text: page.notifyBadges ? qsTr("Active") : qsTr("Muted")
                                tone: page.notifyBadges ? "success" : "neutral"
                                dot: true
                                compact: true
                            }
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Show unread status badges")
                            checked: page.notifyBadges
                            onToggled: page.notifyBadges = checked
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Play subtle completion chimes")
                            checked: page.notifySounds
                            onToggled: page.notifySounds = checked
                        }

                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                            text: qsTr("All controls preserve keyboard Tab traversal and Space/Enter activation without blocking during view transitions.")
                        }
                    }

                    // Tab 2: Storage
                    ColumnLayout {
                        spacing: Theme.spaceMd

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Cache & Resources")
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                            Action {
                                text: page.checkingStorage ? qsTr("Stop Check") : qsTr("Recheck")
                                emphasized: false
                                outlined: true
                                onClicked: page.checkingStorage = !page.checkingStorage
                            }
                        }

                        SkeletonPlaceholder {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            loading: page.checkingStorage

                            Surface {
                                anchors.fill: parent
                                tone: "subtle"
                                outlined: true
                                padding: Theme.spaceMd
                                cornerRadius: Theme.cornerSmall

                                RowLayout {
                                    anchors.fill: parent
                                    Label {
                                        Layout.fillWidth: true
                                        text: qsTr("Compiled QSB shader cache")
                                        color: Theme.ink
                                        font.pixelSize: Theme.bodySize
                                    }
                                    StateBadge {
                                        text: qsTr("12 KB")
                                        tone: "info"
                                        compact: true
                                    }
                                }
                            }
                        }

                        SkeletonPlaceholder {
                            Layout.fillWidth: true
                            implicitHeight: 54
                            loading: page.checkingStorage

                            Surface {
                                anchors.fill: parent
                                tone: "subtle"
                                outlined: true
                                padding: Theme.spaceMd
                                cornerRadius: Theme.cornerSmall

                                RowLayout {
                                    anchors.fill: parent
                                    Label {
                                        Layout.fillWidth: true
                                        text: qsTr("Runtime snapshot LRU cap")
                                        color: Theme.ink
                                        font.pixelSize: Theme.bodySize
                                    }
                                    StateBadge {
                                        text: qsTr("64 max")
                                        tone: "success"
                                        compact: true
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Reveal {
            Layout.fillWidth: true
            shown: page.showSavedBanner
            mode: "expand"

            Surface {
                width: parent ? parent.width : 0
                tone: "subtle"
                outlined: true
                padding: Theme.spaceMd
                cornerRadius: Theme.cornerMedium

                RowLayout {
                    width: parent.width
                    spacing: Theme.spaceSm
                    StateBadge {
                        text: qsTr("Saved")
                        tone: "success"
                        dot: true
                    }
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.ink
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Appearance preferences applied immediately across all surfaces.")
                    }
                    Action {
                        text: qsTr("Dismiss")
                        emphasized: false
                        outlined: true
                        onClicked: page.showSavedBanner = false
                    }
                }
            }
        }
    }
}
