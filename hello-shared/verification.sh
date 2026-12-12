# 1. Verify AArch64 architecture
file hello libmessage.so

# 2. Check NEEDED libraries and RUNPATH ($ORIGIN) in hello
${CROSS_COMPILE}readelf -d hello

# 3. Check NEEDED libraries in libmessage.so (shows libc.so.6)
${CROSS_COMPILE}readelf -d libmessage.so

# 4. Check symbols (print_message UND in hello, defined in libmessage.so)
${CROSS_COMPILE}readelf -sW hello | grep print_message
${CROSS_COMPILE}readelf -sW libmessage.so | grep print_message

