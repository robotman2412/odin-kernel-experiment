package efi

// UEFI specification, sections 4.4 and 7. Fields must remain in firmware order.
EfiBootServices_SIGNATURE :: 0x56524553_544f4f42
EFI_PAGE_SIZE :: 4096
EFI_MEMORY_DESCRIPTOR_VERSION :: 1

EfiAllocateType :: enum u32 {
	AllocateAnyPages,
	AllocateMaxAddress,
	AllocateAddress,
	MaxAllocateType,
}

EfiMemoryType :: enum u32 {
	ReservedMemoryType,
	LoaderCode,
	LoaderData,
	BootServicesCode,
	BootServicesData,
	RuntimeServicesCode,
	RuntimeServicesData,
	ConventionalMemory,
	UnusableMemory,
	ACPIReclaimMemory,
	ACPIMemoryNVS,
	MemoryMappedIO,
	MemoryMappedIOPortSpace,
	PalCode,
	PersistentMemory,
	UnacceptedMemoryType,
	MaxMemoryType,
}

// Iterate GetMemoryMap results by descriptor_size, not size_of(EfiMemoryDescriptor).
EfiMemoryDescriptor :: struct {
	type:            EfiMemoryType,
	physical_start:  EfiPhysicalAddress,
	virtual_start:   EfiVirtualAddress,
	number_of_pages: u64,
	attribute:       u64,
}

EfiTimerDelay :: enum u32 { Cancel, Periodic, Relative }
EfiInterfaceType :: enum u32 { NativeInterface }
EfiLocateSearchType :: enum u32 { AllHandles, ByRegisterNotify, ByProtocol }

EfiOpenProtocolInformationEntry :: struct {
	agent_handle:      EfiHandle,
	controller_handle: EfiHandle,
	attributes:        u32,
	open_count:        u32,
}

EFI_TPL_APPLICATION :: 4
EFI_TPL_CALLBACK :: 8
EFI_TPL_NOTIFY :: 16
EFI_TPL_HIGH_LEVEL :: 31

EFI_EVT_TIMER :: u32(0x80000000)
EFI_EVT_RUNTIME :: u32(0x40000000)
EFI_EVT_NOTIFY_WAIT :: u32(0x00000100)
EFI_EVT_NOTIFY_SIGNAL :: u32(0x00000200)
EFI_EVT_SIGNAL_EXIT_BOOT_SERVICES :: u32(0x00000201)
EFI_EVT_SIGNAL_VIRTUAL_ADDRESS_CHANGE :: u32(0x60000202)

EFI_OPEN_PROTOCOL_BY_HANDLE_PROTOCOL :: u32(0x01)
EFI_OPEN_PROTOCOL_GET_PROTOCOL :: u32(0x02)
EFI_OPEN_PROTOCOL_TEST_PROTOCOL :: u32(0x04)
EFI_OPEN_PROTOCOL_BY_CHILD_CONTROLLER :: u32(0x08)
EFI_OPEN_PROTOCOL_BY_DRIVER :: u32(0x10)
EFI_OPEN_PROTOCOL_EXCLUSIVE :: u32(0x20)

EfiEventNotify :: type_of(efi_event_notify)

// Boot services are callable only until a successful ExitBootServices.
// These functions take no implicit table/"this" argument.
EfiBootServices :: struct {
	header:                                 EfiTableHeader,
	raise_tpl:                              type_of(EfiBootServices_raise_tpl),
	restore_tpl:                            type_of(EfiBootServices_restore_tpl),
	allocate_pages:                         type_of(EfiBootServices_allocate_pages),
	free_pages:                             type_of(EfiBootServices_free_pages),
	get_memory_map:                         type_of(EfiBootServices_get_memory_map),
	allocate_pool:                          type_of(EfiBootServices_allocate_pool),
	free_pool:                              type_of(EfiBootServices_free_pool),
	create_event:                           type_of(EfiBootServices_create_event),
	set_timer:                              type_of(EfiBootServices_set_timer),
	wait_for_event:                         type_of(EfiBootServices_wait_for_event),
	signal_event:                           type_of(EfiBootServices_signal_event),
	close_event:                            type_of(EfiBootServices_close_event),
	check_event:                            type_of(EfiBootServices_check_event),
	install_protocol_interface:             type_of(EfiBootServices_install_protocol_interface),
	reinstall_protocol_interface:           type_of(EfiBootServices_reinstall_protocol_interface),
	uninstall_protocol_interface:           type_of(EfiBootServices_uninstall_protocol_interface),
	handle_protocol:                        type_of(EfiBootServices_handle_protocol),
	reserved:                               rawptr,
	register_protocol_notify:               type_of(EfiBootServices_register_protocol_notify),
	locate_handle:                          type_of(EfiBootServices_locate_handle),
	locate_device_path:                     type_of(EfiBootServices_locate_device_path),
	install_configuration_table:            type_of(EfiBootServices_install_configuration_table),
	load_image:                             type_of(EfiBootServices_load_image),
	start_image:                            type_of(EfiBootServices_start_image),
	exit:                                   type_of(EfiBootServices_exit),
	unload_image:                           type_of(EfiBootServices_unload_image),
	exit_boot_services:                     type_of(EfiBootServices_exit_boot_services),
	get_next_monotonic_count:               type_of(EfiBootServices_get_next_monotonic_count),
	stall:                                  type_of(EfiBootServices_stall),
	set_watchdog_timer:                     type_of(EfiBootServices_set_watchdog_timer),
	connect_controller:                     type_of(EfiBootServices_connect_controller),
	disconnect_controller:                  type_of(EfiBootServices_disconnect_controller),
	open_protocol:                          type_of(EfiBootServices_open_protocol),
	close_protocol:                         type_of(EfiBootServices_close_protocol),
	open_protocol_information:              type_of(EfiBootServices_open_protocol_information),
	protocols_per_handle:                   type_of(EfiBootServices_protocols_per_handle),
	locate_handle_buffer:                   type_of(EfiBootServices_locate_handle_buffer),
	locate_protocol:                        type_of(EfiBootServices_locate_protocol),
	install_multiple_protocol_interfaces:   type_of(EfiBootServices_install_multiple_protocol_interfaces),
	uninstall_multiple_protocol_interfaces: type_of(EfiBootServices_uninstall_multiple_protocol_interfaces),
	calculate_crc32:                        type_of(EfiBootServices_calculate_crc32),
	copy_mem:                               type_of(EfiBootServices_copy_mem),
	set_mem:                                type_of(EfiBootServices_set_mem),
	create_event_ex:                        type_of(EfiBootServices_create_event_ex),
}

@(private = "file")
@(default_calling_convention = EFI_CC)
foreign _ {
	efi_event_notify :: proc(event: EfiEvent, user_data: rawptr) ---
	EfiBootServices_raise_tpl :: proc(new_tpl: EfiTpl) -> EfiTpl ---
	EfiBootServices_restore_tpl :: proc(old_tpl: EfiTpl) ---
	EfiBootServices_allocate_pages :: proc(allocation_type: EfiAllocateType, memory_type: EfiMemoryType, pages: uint, memory: ^EfiPhysicalAddress) -> EfiStatus ---
	EfiBootServices_free_pages :: proc(memory: EfiPhysicalAddress, pages: uint) -> EfiStatus ---
	EfiBootServices_get_memory_map :: proc(memory_map_size: ^uint, memory_map: [^]EfiMemoryDescriptor, map_key: ^uint, descriptor_size: ^uint, descriptor_version: ^u32) -> EfiStatus ---
	EfiBootServices_allocate_pool :: proc(pool_type: EfiMemoryType, size: uint, buffer: ^rawptr) -> EfiStatus ---
	EfiBootServices_free_pool :: proc(buffer: rawptr) -> EfiStatus ---
	EfiBootServices_create_event :: proc(event_type: u32, notify_tpl: EfiTpl, notify_function: EfiEventNotify, notify_context: rawptr, event: ^EfiEvent) -> EfiStatus ---
	EfiBootServices_set_timer :: proc(event: EfiEvent, timer_type: EfiTimerDelay, trigger_time: u64) -> EfiStatus ---
	EfiBootServices_wait_for_event :: proc(number_of_events: uint, events: [^]EfiEvent, index: ^uint) -> EfiStatus ---
	EfiBootServices_signal_event :: proc(event: EfiEvent) -> EfiStatus ---
	EfiBootServices_close_event :: proc(event: EfiEvent) -> EfiStatus ---
	EfiBootServices_check_event :: proc(event: EfiEvent) -> EfiStatus ---
	EfiBootServices_install_protocol_interface :: proc(handle: ^EfiHandle, protocol: ^EfiGuid, interface_type: EfiInterfaceType, interface: rawptr) -> EfiStatus ---
	EfiBootServices_reinstall_protocol_interface :: proc(handle: EfiHandle, protocol: ^EfiGuid, old_interface: rawptr, new_interface: rawptr) -> EfiStatus ---
	EfiBootServices_uninstall_protocol_interface :: proc(handle: EfiHandle, protocol: ^EfiGuid, interface: rawptr) -> EfiStatus ---
	EfiBootServices_handle_protocol :: proc(handle: EfiHandle, protocol: ^EfiGuid, interface: ^rawptr) -> EfiStatus ---
	EfiBootServices_register_protocol_notify :: proc(protocol: ^EfiGuid, event: EfiEvent, registration: ^rawptr) -> EfiStatus ---
	EfiBootServices_locate_handle :: proc(search_type: EfiLocateSearchType, protocol: ^EfiGuid, search_key: rawptr, buffer_size: ^uint, buffer: [^]EfiHandle) -> EfiStatus ---
	EfiBootServices_locate_device_path :: proc(protocol: ^EfiGuid, device_path: ^^EfiDevicePath, device: ^EfiHandle) -> EfiStatus ---
	EfiBootServices_install_configuration_table :: proc(guid: ^EfiGuid, table: rawptr) -> EfiStatus ---
	EfiBootServices_load_image :: proc(boot_policy: bool, parent_image_handle: EfiHandle, device_path: ^EfiDevicePath, source_buffer: rawptr, source_size: uint, image_handle: ^EfiHandle) -> EfiStatus ---
	EfiBootServices_start_image :: proc(image_handle: EfiHandle, exit_data_size: ^uint, exit_data: ^cstring16) -> EfiStatus ---
	EfiBootServices_exit :: proc(image_handle: EfiHandle, exit_status: EfiStatus, exit_data_size: uint, exit_data: cstring16) -> EfiStatus ---
	EfiBootServices_unload_image :: proc(image_handle: EfiHandle) -> EfiStatus ---
	EfiBootServices_exit_boot_services :: proc(image_handle: EfiHandle, map_key: uint) -> EfiStatus ---
	EfiBootServices_get_next_monotonic_count :: proc(count: ^u64) -> EfiStatus ---
	EfiBootServices_stall :: proc(microseconds: uint) -> EfiStatus ---
	EfiBootServices_set_watchdog_timer :: proc(timeout: uint, watchdog_code: u64, data_size: uint, data: cstring16) -> EfiStatus ---
	EfiBootServices_connect_controller :: proc(controller_handle: EfiHandle, driver_image_handle: [^]EfiHandle, remaining_device_path: ^EfiDevicePath, recursive: bool) -> EfiStatus ---
	EfiBootServices_disconnect_controller :: proc(controller_handle: EfiHandle, driver_image_handle: EfiHandle, child_handle: EfiHandle) -> EfiStatus ---
	EfiBootServices_open_protocol :: proc(handle: EfiHandle, protocol: ^EfiGuid, interface: ^rawptr, agent_handle: EfiHandle, controller_handle: EfiHandle, attributes: u32) -> EfiStatus ---
	EfiBootServices_close_protocol :: proc(handle: EfiHandle, protocol: ^EfiGuid, agent_handle: EfiHandle, controller_handle: EfiHandle) -> EfiStatus ---
	EfiBootServices_open_protocol_information :: proc(handle: EfiHandle, protocol: ^EfiGuid, entry_buffer: ^[^]EfiOpenProtocolInformationEntry, entry_count: ^uint) -> EfiStatus ---
	EfiBootServices_protocols_per_handle :: proc(handle: EfiHandle, protocol_buffer: ^[^]^EfiGuid, protocol_buffer_count: ^uint) -> EfiStatus ---
	EfiBootServices_locate_handle_buffer :: proc(search_type: EfiLocateSearchType, protocol: ^EfiGuid, search_key: rawptr, number_of_handles: ^uint, buffer: ^[^]EfiHandle) -> EfiStatus ---
	EfiBootServices_locate_protocol :: proc(protocol: ^EfiGuid, registration: rawptr, interface: ^rawptr) -> EfiStatus ---
	EfiBootServices_install_multiple_protocol_interfaces :: proc(handle: ^EfiHandle, #c_vararg args: ..rawptr) -> EfiStatus ---
	EfiBootServices_uninstall_multiple_protocol_interfaces :: proc(handle: EfiHandle, #c_vararg args: ..rawptr) -> EfiStatus ---
	EfiBootServices_calculate_crc32 :: proc(data: rawptr, data_size: uint, crc32: ^u32) -> EfiStatus ---
	EfiBootServices_copy_mem :: proc(destination: rawptr, source: rawptr, length: uint) ---
	EfiBootServices_set_mem :: proc(buffer: rawptr, size: uint, value: u8) ---
	EfiBootServices_create_event_ex :: proc(event_type: u32, notify_tpl: EfiTpl, notify_function: EfiEventNotify, notify_context: rawptr, event_group: ^EfiGuid, event: ^EfiEvent) -> EfiStatus ---
}

// Catch accidental padding or slot changes in the 64-bit firmware ABI.
when size_of(uintptr) == 8 {
	#assert(size_of(EfiMemoryDescriptor) == 40)
	#assert(offset_of(EfiMemoryDescriptor, physical_start) == 8)
	#assert(offset_of(EfiBootServices, allocate_pages) == 40)
	#assert(offset_of(EfiBootServices, handle_protocol) == 152)
	#assert(offset_of(EfiBootServices, reserved) == 160)
	#assert(offset_of(EfiBootServices, exit_boot_services) == 232)
	#assert(offset_of(EfiBootServices, open_protocol) == 280)
	#assert(offset_of(EfiBootServices, locate_protocol) == 320)
	#assert(offset_of(EfiBootServices, create_event_ex) == 368)
	#assert(size_of(EfiBootServices) == 376)
}
