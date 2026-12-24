# Hasu Motion Consumer Guide & Desktop Handoff

## CMake Integration

```cmake
find_package(Qt6 6.8.2 EXACT REQUIRED COMPONENTS Quick QuickControls2 ShaderTools)
qt_standard_project_setup(REQUIRES 6.8)
add_subdirectory(external/hasu-motion hasu-motion)
target_link_libraries(my_app PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)
```

In `main.cpp`:
```cpp
#include <QtQml/qqmlextensionplugin.h>
Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)
```

In QML:
```qml
import QtQuick
import Hasu.Motion 1.0
```

## Desktop Component Adoption Map

| Desktop Area | Recommended `Hasu.Motion 1.0` Components |
| --- | --- |
| Application shell | `NavigationRail`, `NavigationHost`, `AdaptiveToolbar`, `PanelHeader`, `SharedElementScope` / `SharedElement` |
| List / bank presentation | `SearchField`, `FilterChip`, `SelectableRow`, `AdaptiveSplit`, `ExpressiveField`, `ExpressiveTextArea` |
| Configuration & forms | `ChoiceCard`, `SegmentedControl`, `TabStrip`, `BreadcrumbBar`, `ProgressTrack`, `MotionDialog` |
| Active reading / workflow | `Surface` (opaque), `ChoiceCard` (dynamic height, `mono` option), `Action` variants, `FocusRing` |
| Insights & metrics | `MetricDisplay` (distinguishes missing vs `0`), `ProgressRing`, `SegmentedRing`, `BarSeries`, `DistributionBar`, `Sparkline` |
| Settings & preferences | `TogglePill`, `SectionHeader`, `AdaptiveGrid`, `InlineMessage`, `Theme` profiles/density/fontScale |
| Import / export & status | `AdaptiveSplit`, `ProgressTrack`, `SkeletonPlaceholder`, `MotionDialog`, `InlineMessage`, `NotificationStack` |
| Automatic updates / operations | `OperationPanel`, `OperationStepper`, `StatusIndicator`, `VersionBadge`, `ExpandableSection`, `AnnouncementBanner`, `ActivityIndicator`, `OperationHistoryRow`, `ConfirmationSheet`, `NavigationRail` (compact dot badge) |

## Desktop Update / Operation Integration Example

Motion contains zero networking, GitHub API, filesystem, or package-manager logic. Bind Desktop's own controller state directly to `Hasu.Motion 1.0` primitives:

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

OperationPanel {
    width: parent.width
    stateKey: updater.stateName             // e.g. "idle" | "checking" | "available" | "downloading" | ...
    title: updater.headline
    subtitle: updater.summary
    status: updater.visualStatus            // maps to StatusIndicator statuses
    version: updater.currentVersion
    targetVersion: updater.candidateVersion
    channel: updater.channel
    revision: updater.commitSha

    noticeData: [
        AnnouncementBanner {
            Layout.fillWidth: true
            shown: updater.hasWarningOrError
            tone: updater.isRecovery ? "warning" : "danger"
            title: updater.noticeTitle
            message: updater.noticeMessage
            primaryActionText: updater.primaryNoticeAction
            onPrimaryActionClicked: updater.retry()
        }
    ]

    progressData: [
        OperationStepper { Layout.fillWidth: true; steps: updater.stages },
        ProgressTrack {
            Layout.fillWidth: true
            value: updater.progress          // strictly truthful 0.0..1.0
            indeterminate: updater.isIndeterminate
            snapOnDecrease: true
            accessibleLabel: qsTr("Download progress")
        }
    ]

    ExpandableSection {
        Layout.fillWidth: true
        title: qsTr("Release notes")
        maxContentHeight: 220
        Label {
            Layout.fillWidth: true
            text: updater.releaseNotesMarkdownPlain
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        }
    }

    actionsData: [
        Action {
            text: updater.primaryActionLabel
            variant: updater.isDestructive ? "destructive" : "primary"
            onClicked: updater.needsConfirmation ? confirmSheet.open() : updater.runPrimary()
        }
    ]

    ConfirmationSheet {
        id: confirmSheet
        severity: updater.isRecovery ? "danger" : "info"
        title: updater.confirmTitle
        calloutMessage: updater.confirmWarning
        detailsText: updater.commitSha
        onConfirmed: updater.runPrimary()
    }
}
```

## Important Layout & Usage Contracts

1. Equal-width adjacent `Surface` siblings in `RowLayout`/`GridLayout`: set `Layout.fillWidth: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0`.
2. Inside `Surface` (`Pane`) children, use `parent.width` or `surfaceId.availableWidth` (never `parent.availableWidth`).
3. Inside `Repeater`, wrap `StaggerItem` in an `Item` delegate and bind `index: slot.index` (avoid declaring `required property int index` directly on `StaggerItem`).
4. Inside `ContainerTransform.compactContent`, wrap centered `RowLayout`s inside an `Item` (`Loader` resizes its direct child to fill `compactWidth x compactHeight`).
5. Inside vertical `Flickable`/`ListView`, set `allowVertical: false` on `GestureCard`.
6. When placing text directly over high-intensity `LiquidBackdrop` (`>= 0.45`), use a subtle tonal surface pill (`rgba(Theme.surface, 0.86)`) or keep `intensity <= 0.28`.
7. Reserve `ExpressiveText` `"words"`/`"chars"` for short headings/labels; RTL/bidi and complex scripts automatically fall back to native whole-text shaping.
