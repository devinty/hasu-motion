cmake_minimum_required(VERSION 3.24)
project(HasuMotion VERSION 0.2.0 LANGUAGES CXX)
include(VERSION.cmake)
include(CTest)
find_package(Qt6 6.8.2 EXACT REQUIRED COMPONENTS Quick QuickControls2 ShaderTools)
qt_standard_project_setup(REQUIRES 6.8)

set(HASU_MOTION_QML_FILES
    Theme
    Spring
    SpringDynamics
    Surface
    Action
    Reveal
    StaggerGroup
    StaggerItem
    ContainerTransform
    SharedElementScope
    SharedElement
    FocusRing
    InkHalo
    TogglePill
    MagneticArea
    BrandMark
    ExpressiveText
    AuroraGlow
    LiquidBackdrop
    ShimmerEffect
    GestureCard
    ElasticSheet
    StateBadge
    InteractiveCard
    SkeletonPlaceholder
    NavigationHost
    ProgressTrack
    SegmentedControl
    PanelHeader
    SectionHeader
    AdaptiveSplit
    AdaptiveGrid
    AdaptiveToolbar
    ChoiceCard
    SelectableRow
    ExpressiveField
    SearchField
    ExpressiveTextArea
    FilterChip
    NavigationRail
    TabStrip
    BreadcrumbBar
    MotionDialog
    InlineMessage
    NotificationStack
    MetricDisplay
    ProgressRing
    SegmentedRing
    DistributionBar
    BarSeries
    Sparkline
)

set_source_files_properties(src/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set(HASU_MOTION_QML_PATHS "")
foreach(file ${HASU_MOTION_QML_FILES})
    set_source_files_properties(src/${file}.qml PROPERTIES QT_RESOURCE_ALIAS ${file}.qml)
    list(APPEND HASU_MOTION_QML_PATHS src/${file}.qml)
endforeach()

qt_add_library(hasu_motion STATIC)
qt_add_qml_module(hasu_motion URI Hasu.Motion VERSION 1.0
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/Hasu/Motion"
    QML_FILES ${HASU_MOTION_QML_PATHS})
qt_add_shaders(hasu_motion motion_shaders PREFIX "/hasu/motion" BASE "${CMAKE_CURRENT_SOURCE_DIR}/assets"
    FILES assets/glow.frag assets/aurora.frag assets/sheen.frag)
qt_add_resources(hasu_motion motion_assets PREFIX "/hasu/motion" BASE assets FILES assets/mark.svg)
add_library(Hasu::Motion ALIAS hasu_motionplugin)

if(PROJECT_IS_TOP_LEVEL)
    qt_add_executable(hasu-gallery gallery/main.cpp)
    set_target_properties(hasu-gallery PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN TRUE)
    qt_add_resources(hasu-gallery gallery PREFIX "/" BASE gallery FILES
        gallery/Main.qml
        gallery/pages/OverviewPage.qml
        gallery/pages/FoundationsPage.qml
        gallery/pages/ControlsPage.qml
        gallery/pages/StudioWorkspacePage.qml
        gallery/pages/InsightsPage.qml
        gallery/pages/WorkflowPage.qml
        gallery/pages/SpringsPage.qml
        gallery/pages/FeedbackPage.qml
        gallery/pages/MorphPage.qml
        gallery/pages/ChoreographyPage.qml
        gallery/pages/TypographyPage.qml
        gallery/pages/ShadersPage.qml
        gallery/pages/GesturesPage.qml
        gallery/pages/LayoutsPage.qml
        gallery/pages/WorkspacePage.qml
        gallery/pages/NavigationDemoPage.qml
    )
    target_link_libraries(hasu-gallery PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)
    if(MSVC)
        target_compile_options(hasu-gallery PRIVATE /W4)
    else()
        target_compile_options(hasu-gallery PRIVATE -Wall -Wextra -Wpedantic)
    endif()
    if(BUILD_TESTING)
        find_package(Qt6 6.8.2 EXACT REQUIRED COMPONENTS Test)
        qt_add_executable(motion_interaction tests/interaction.cpp)
        set_target_properties(motion_interaction PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN TRUE)
        qt_add_resources(motion_interaction interaction PREFIX "/" BASE tests FILES
            tests/Interaction.qml
            tests/Suite.qml
        )
        target_link_libraries(motion_interaction PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2 Qt6::Test)
        if(MSVC)
            target_compile_options(motion_interaction PRIVATE /W4)
        else()
            target_compile_options(motion_interaction PRIVATE -Wall -Wextra -Wpedantic)
        endif()
        add_test(NAME motion_interaction COMMAND motion_interaction)
        set_tests_properties(motion_interaction PROPERTIES TIMEOUT 30 ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
        add_test(NAME motion_gallery COMMAND "${CMAKE_COMMAND}" "-DGALLERY=$<TARGET_FILE:hasu-gallery>"
            -P "${CMAKE_CURRENT_SOURCE_DIR}/tests/gallery.cmake")
        set_tests_properties(motion_gallery PROPERTIES TIMEOUT 30)
    endif()
endif()
