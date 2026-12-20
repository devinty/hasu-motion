execute_process(
    COMMAND "${CMAKE_COMMAND}" -E env QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
            "${GALLERY}" --smoke
    RESULT_VARIABLE status ERROR_VARIABLE diagnostics
)
if(NOT status EQUAL 0 OR diagnostics MATCHES "qrc:|ReferenceError|TypeError|Binding loop|Unable to assign|Cannot assign|is not defined")
    message(FATAL_ERROR "Gallery failed to render: ${status}\n${diagnostics}")
endif()
