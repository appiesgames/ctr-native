# Native builds prepare standalone tools next to the source-tree assets used by
# development builds. Only the game target needs them.
if(WIN32)
    find_program(CTR_TRACK_TOOLS_POWERSHELL NAMES pwsh powershell REQUIRED)
    add_custom_target(ctr_track_tools
        COMMAND "${CTR_TRACK_TOOLS_POWERSHELL}"
            -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass
            -File "${CMAKE_SOURCE_DIR}/scripts/setup-track-tools.ps1"
            -Assets "${CMAKE_SOURCE_DIR}/assets"
            -Cache "${CMAKE_BINARY_DIR}/_deps/track-tools"
        COMMENT "Verifying Windows track import tools (download if missing)"
        VERBATIM
    )
    add_dependencies(crash_team_racing_expanded ctr_track_tools)
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    add_custom_target(ctr_track_tools
        COMMAND "${CMAKE_COMMAND}"
            "-DASSETS=${CMAKE_SOURCE_DIR}/assets"
            "-DCACHE_DIR=${CMAKE_BINARY_DIR}/_deps/track-tools"
            -P "${CMAKE_SOURCE_DIR}/scripts/setup-track-tools.cmake"
        COMMENT "Verifying Linux track import tools (download if missing)"
        VERBATIM
    )
    add_dependencies(crash_team_racing_expanded ctr_track_tools)
endif()
