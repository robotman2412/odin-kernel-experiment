project(
    'prekernel',
    'c',
    version: '0.0.1',
)

add_global_arguments(
    '-ffreestanding',
    '-fpie',
    language: 'c',
)

subdir('common')

odin_dep = meson.get_compiler('c').find_library(
    'odin',
    dirs: meson.current_build_dir() / '..' / 'odin_prekernel',
    static: true,
)

pe_machine = {
    'x86_64': '0x8664',
    'riscv64': '0x5064',
    'loongarch64': '0x6264',
}[host_machine.cpu_family()]

executable(
    'prekernel',
    'efistub/reloc_' + host_machine.cpu_family() + '.S',
    install: true,
    dependencies: [common_dep, odin_dep],
    include_directories: ['efistub'],
    link_args: [
        '-nodefaultlibs',
        '-nostartfiles',
        '-Wl,-pie,-Bsymbolic,--no-dynamic-linker',
        '-Wl,--defsym=__pe_machine=' + pe_machine,
        '-T' + meson.current_source_dir() + '/efistub/pe.ld',
    ],
    link_depends: files('efistub/pe.ld'),
)
