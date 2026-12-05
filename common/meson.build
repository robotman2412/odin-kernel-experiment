
common_srcs = [
    'crt.c',
]

common_include = [
    '.'
]

common_target = static_library(
    'common',
    common_srcs,
    include_directories: common_include,
)

common_dep = declare_dependency(
    link_with: common_target,
    include_directories: common_include,
)
