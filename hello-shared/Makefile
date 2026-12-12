CROSS_COMPILE ?= aarch64-linux-
CC := $(CROSS_COMPILE)gcc

CFLAGS := -Wall -Wextra -O2
LDFLAGS := -L. -Wl,-rpath,'$$ORIGIN'
LDLIBS := -lmessage

TARGET := hello
LIB := libmessage.so

APP_OBJS := main.o
LIB_OBJS := message.o

.PHONY: all clean

all: $(TARGET) $(LIB)

$(LIB): $(LIB_OBJS)
	$(CC) -shared -o $@ $^

$(LIB_OBJS): %.o: %.c
	$(CC) $(CFLAGS) -fPIC -c $< -o $@

$(TARGET): $(APP_OBJS) $(LIB)
	$(CC) $(APP_OBJS) $(LDFLAGS) $(LDLIBS) -o $@

$(APP_OBJS): %.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(TARGET) $(LIB) $(APP_OBJS) $(LIB_OBJS)

