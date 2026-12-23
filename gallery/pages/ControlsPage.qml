pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property int selectedChoice: 0
    property int chipFilter: 0
    property int tabIndex: 0
    property bool busyBtn: false
    property string fieldValue: ""
    property string searchValue: ""

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        PanelHeader {
            Layout.fillWidth: true
            title: qsTr("Controls, Forms & Overlays")
            subtitle: qsTr("Reusable Action variants, ChoiceCard dynamic wrapping, inputs, FilterChips, TabStrip, BreadcrumbBar, MotionDialog, and InlineMessage.")
            titleRole: "headline"
            titleMode: "words"
        }

        // Action variants
        Surface {
            Layout.fillWidth: true
            tone: "subtle"
            outlined: true
            cornerRadius: Theme.cornerLg

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.itemSpacing

                SectionHeader {
                    Layout.fillWidth: true
                    title: qsTr("Action Variants")
                    subtitle: qsTr("Opt-in variant styles preserving legacy defaults.")
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.toolbarSpacing
                    Action { text: qsTr("Primary"); variant: "primary" }
                    Action { text: qsTr("Secondary"); variant: "secondary" }
                    Action { text: qsTr("Outlined"); variant: "outlined" }
                    Action { text: qsTr("Text"); variant: "text" }
                    Action { text: qsTr("Destructive"); variant: "destructive" }
                    Action { text: qsTr("Compact"); variant: "compact" }
                    Action { iconText: "+"; variant: "icon"; font.pixelSize: Theme.titleMediumSize; Accessible.name: qsTr("Add item") }
                    Action {
                        text: page.busyBtn ? qsTr("Saving...") : qsTr("Toggle Loading")
                        loading: page.busyBtn
                        onClicked: page.busyBtn = !page.busyBtn
                    }
                    Action { text: qsTr("Disabled"); enabled: false }
                }
            }
        }

        // Navigation bits: BreadcrumbBar & TabStrip
        Surface {
            Layout.fillWidth: true
            tone: "elevated"
            outlined: true
            cornerRadius: Theme.cornerLg

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.itemSpacing

                BreadcrumbBar {
                    Layout.fillWidth: true
                    model: [qsTr("Library"), qsTr("Components"), qsTr("Navigation"), qsTr("TabStrip")]
                }

                TabStrip {
                    Layout.fillWidth: true
                    model: [qsTr("Overview"), qsTr("Specs"), qsTr("States"), qsTr("Accessibility"), { label: qsTr("Disabled"), disabled: true }]
                    currentIndex: page.tabIndex
                    onActivated: function(idx) { page.tabIndex = idx }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Repeater {
                        model: [
                            { label: qsTr("All"), count: 42 },
                            { label: qsTr("Active"), count: 14 },
                            { label: qsTr("Verified"), count: 28 }
                        ]
                        delegate: FilterChip {
                            required property var modelData
                            required property int index
                            text: modelData.label
                            hasCount: true
                            count: modelData.count
                            selected: page.chipFilter === index
                            onToggled: page.chipFilter = index
                        }
                    }
                    FilterChip { text: qsTr("Removable Tag"); removable: true; selected: true; tone: "info" }
                }
            }
        }

        // Inputs
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 260
            maxColumns: 2
            gap: Theme.itemSpacing

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                cornerRadius: Theme.cornerLg

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing

                    SearchField {
                        Layout.fillWidth: true
                        text: page.searchValue
                        shortcutHint: "Ctrl+K"
                        placeholderText: qsTr("Search reusable items...")
                        onTextChanged: page.searchValue = text
                    }

                    ExpressiveField {
                        Layout.fillWidth: true
                        label: qsTr("Project Name")
                        placeholderText: qsTr("Enter a label...")
                        supportingText: qsTr("Native editing, selection, undo/redo, and IME preserved.")
                        clearable: true
                        text: page.fieldValue
                        onTextChanged: page.fieldValue = text
                    }

                    ExpressiveField {
                        Layout.fillWidth: true
                        label: qsTr("Error Example")
                        text: "invalid/path"
                        errorText: qsTr("Contains a reserved separator character.")
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                cornerRadius: Theme.cornerLg

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing

                    ExpressiveTextArea {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        label: qsTr("Technical Notes (Monospace)")
                        mono: true
                        text: "Hasu.Motion 1.0\nAdaptiveSplit + ChoiceCard + Sparkline\nZero Kernel or Desktop dependencies."
                        supportingText: qsTr("Supports dynamic wrapping and read-only selection.")
                    }
                }
            }
        }

        // ChoiceCards
        SectionHeader {
            Layout.fillWidth: true
            title: qsTr("ChoiceCard (Dynamic Natural Height)")
            subtitle: qsTr("Single selection with short, multiline, and monospace technical content.")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            ChoiceCard {
                Layout.fillWidth: true
                leadingLabel: "A"
                title: qsTr("Concise single-line option")
                selected: page.selectedChoice === 0
                onClicked: page.selectedChoice = 0
            }
            ChoiceCard {
                Layout.fillWidth: true
                leadingLabel: "B"
                title: qsTr("Multiline wrapping option demonstrating automatic natural height derived from the assigned container width without fixed-height clipping or sibling overlap.")
                subtitle: qsTr("Secondary metadata stays clearly legible in both dark and light modes.")
                selected: page.selectedChoice === 1
                onClicked: page.selectedChoice = 1
            }
            ChoiceCard {
                Layout.fillWidth: true
                leadingLabel: "C"
                mono: true
                title: "cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release && ctest --test-dir build"
                selected: page.selectedChoice === 2
                onClicked: page.selectedChoice = 2
            }
        }

        // Feedback & Dialog trigger
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceLg
            CheckControl { text: qsTr("Enable previews"); checked: true }
            RadioControl { text: qsTr("Option A"); checked: true }
            RadioControl { text: qsTr("Option B") }
            ValueSlider { Layout.fillWidth: true; value: 0.62 }
            DragHandle {}
            Action {
                text: qsTr("Popover")
                variant: "outlined"
                onClicked: demoPopover.open()
            }
        }

        StateView {
            Layout.fillWidth: true
            state: "empty"
            title: qsTr("No items selected")
            message: qsTr("Reusable loading, empty, error, and unavailable state surface with optional retry action.")
            actionText: qsTr("Refresh")
        }

        InlineMessage {
            Layout.fillWidth: true
            tone: "info"
            title: qsTr("Inline Feedback")
            message: qsTr("Use MotionDialog for modal confirmation and NotificationStack for transient toasts.")
            actionText: qsTr("Open Dialog")
            onActionClicked: demoDialog.open()
        }

        MotionPopover {
            id: demoPopover
            x: 120; y: 240
            Label {
                text: qsTr("Floating MotionPopover (Escape closes)")
                color: Theme.ink
            }
        }

        MotionDialog {
            id: demoDialog
            title: qsTr("Confirm Configuration")
            description: qsTr("Modal dialog with sticky header, scrollable body, and accessible footer.")
            primaryText: qsTr("Apply")
            secondaryText: qsTr("Cancel")
            onPrimaryClicked: demoDialog.close()
            onSecondaryClicked: demoDialog.close()

            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.ink
                text: qsTr("Press Escape or Cancel to dismiss without applying changes. Keyboard focus is restored cleanly on close.")
            }
        }
    }
}
