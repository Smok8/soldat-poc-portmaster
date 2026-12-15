/* glibc >= 2.34 removed __libc_csu_init/fini; FPC 3.2.2 cprt0.o still
   references them. Empty stubs are safe: modern glibc runs init via
   .init_array handled by __libc_start_main. */
void __libc_csu_init(void) {}
void __libc_csu_fini(void) {}
