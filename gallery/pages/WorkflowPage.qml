pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property int step: 0
    property string profileName: "Desktop Studio"
    property int modeChoice: 0
    property bool submitted: false
    property bool hasError: false

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        PanelHeader {
            Layout.fillWidth: true
            title: qsTr("Focused Workflow")
            subtitle: qsTr("Multi-step generic configuration using TabStrip, BreadcrumbBar, ChoiceCard, ProgressTrack, and MotionDialog.")
            titleMode: "simple"
            statusText: page.submitted ? qsTr("Complete") : qsTr("Step %1/3").arg(page.step + 1)
            statusTone: page.submitted ? "success" : "accent"
        }

        BreadcrumbBar {
            Layout.fillWidth: true
            model: [qsTr("Setup"), qsTr("Identity"), qsTr("Behavior"), qsTr("Review")].slice(0, page.step + 2)
            onActivated: function(idx) {
                if (idx >= 1)
                    page.step = Math.min(2, idx - 1)
            }
        }

        TabStrip {
            Layout.fillWidth: true
            model: [qsTr("1. Identity"), qsTr("2. Behavior"), qsTr("3. Review")]
            currentIndex: page.step
            onActivated: function(idx) { page.step = idx; page.hasError = false }
        }

        ProgressTrack {
            Layout.fillWidth: true
            value: page.submitted ? 1.0 : ((page.step + 1) / 3.0)
            tone: page.submitted ? "success" : "accent"
        }

        InlineMessage {
            visible: page.hasError
            Layout.fillWidth: true
            tone: "danger"
            title: qsTr("Name required")
            message: qsTr("Provide a non-empty configuration name before continuing.")
            dismissible: true
            onDismissed: page.hasError = false
        }

        InlineMessage {
            visible: page.submitted
            Layout.fillWidth: true
            tone: "success"
            title: qsTr("Configuration applied")
            message: qsTr("Generic workflow completed cleanly with zero errors.")
            actionText: qsTr("Restart")
            onActionClicked: { page.submitted = false; page.step = 0 }
        }

        Surface {
            Layout.fillWidth: true
            tone: "elevated"
            outlined: true
            cornerRadius: Theme.cornerLg

            NavigationHost {
                width: parent.width
                implicitHeight: Math.max(200, stepStack.currentItem ? stepStack.currentItem.implicitHeight : 200)
                transitionKey: page.step
                slideDistance: 18

                StackLayout {
                    id: stepStack
                    width: parent.width
                    currentIndex: page.step
                    readonly property Item currentItem: children[currentIndex] ? children[currentIndex] : null

                    // Step 0
                    ColumnLayout {
                        spacing: Theme.itemSpacing
                        SectionHeader { Layout.fillWidth: true; title: qsTr("Profile Identity") }
                        ExpressiveField {
                            Layout.fillWidth: true
                            label: qsTr("Configuration Name")
                            placeholderText: qsTr("e.g., Studio Dark")
                            clearable: true
                            text: page.profileName
                            errorText: page.hasError ? qsTr("Required field") : ""
                            onTextChanged: { page.profileName = text; if (text.trim().length > 0) page.hasError = false }
                        }
                        ExpressiveTextArea {
                            Layout.fillWidth: true
                            label: qsTr("Description")
                            text: qsTr("Balanced desktop configuration combining opaque tonal elevation and snappy spring transitions.")
                        }
                    }

                    // Step 1
                    ColumnLayout {
                        spacing: Theme.spaceSm
                        SectionHeader { Layout.fillWidth: true; title: qsTr("Select Behavior Preset") }
                        ChoiceCard {
                            Layout.fillWidth: true
                            leadingLabel: "1"
                            title: qsTr("Balanced")
                            subtitle: qsTr("Responsive springs with restrained ambient effects.")
                            selected: page.modeChoice === 0
                            onClicked: page.modeChoice = 0
                        }
                        ChoiceCard {
                            Layout.fillWidth: true
                            leadingLabel: "2"
                            title: qsTr("Calm")
                            subtitle: qsTr("Reading-oriented stability with minimal decorative movement.")
                            selected: page.modeChoice === 1
                            onClicked: page.modeChoice = 1
                        }
                        ChoiceCard {
                            Layout.fillWidth: true
                            leadingLabel: "3"
                            title: qsTr("Expressive")
                            subtitle: qsTr("Pronounced tactile transforms and spatial continuity.")
                            selected: page.modeChoice === 2
                            onClicked: page.modeChoice = 2
                        }
                    }

                    // Step 2
                    ColumnLayout {
                        spacing: Theme.itemSpacing
                        SectionHeader { Layout.fillWidth: true; title: qsTr("Review Summary") }
                        Surface {
                            Layout.fillWidth: true
                            tone: "subtle"
                            outlined: true
                            cornerRadius: Theme.cornerMd
                            ColumnLayout {
                                width: parent.width
                                spacing: 6
                                Label { text: qsTr("Name: %1").arg(page.profileName); color: Theme.ink; font.bold: true }
                                Label {
                                    text: qsTr("Preset: %1").arg(page.modeChoice === 0 ? "Balanced" : (page.modeChoice === 1 ? "Calm" : "Expressive"))
                                    color: Theme.inkMuted
                                }
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Action {
                text: qsTr("Back")
                variant: "outlined"
                enabled: page.step > 0
                onClicked: page.step = Math.max(0, page.step - 1)
            }
            Item { Layout.fillWidth: true }
            Action {
                text: page.step < 2 ? qsTr("Continue") : qsTr("Apply")
                variant: "primary"
                onClicked: {
                    if (page.step === 0 && page.profileName.trim().length === 0) {
                        page.hasError = true
                        return
                    }
                    if (page.step < 2)
                        page.step += 1
                    else
                        confirmDlg.open()
                }
            }
        }

        MotionDialog {
            id: confirmDlg
            title: qsTr("Apply Configuration?")
            description: qsTr("Saves '%1' to the active preview session.").arg(page.profileName)
            primaryText: qsTr("Apply")
            secondaryText: qsTr("Cancel")
            onPrimaryClicked: { page.submitted = true; confirmDlg.close() }
            onSecondaryClicked: confirmDlg.close()
        }
    }
}
