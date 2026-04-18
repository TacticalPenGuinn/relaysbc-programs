# Makefile for XC8 assembler
# Project: kbddisp
# Target: PIC16F720
# Date: Sun Sep 07 2025

# Tools
AS = pic-as
CC = xc8-cc
RM = rm -f

# Output directory
BUILD_DIR = build/kbddisp

# Source and include files
SOURCES = main.s
OBJECTS = $(BUILD_DIR)/main.o
INCLUDES = uart.inc macros.inc

# Output files
TARGET = $(BUILD_DIR)/kbddisp.hex

# Assembler flags
ASFLAGS = -xassembler-with-cpp -mcpu=16F720 -mdfp=/opt/microchip/xc8/v$(XC8_VERSION)/dfp/Microchip/PIC16Fxxx_DFP/$(DFP_VERSION)/xc8 -I/opt/microchip/xc8/v3.10/pic/include

# Linker flags
LDFLAGS = -mcpu=16F720 -mdfp=/opt/microchip/xc8/v$(XC8_VERSION)/dfp/Microchip/PIC16Fxxx_DFP/$(DFP_VERSION)/xc8

# Default target
all: $(TARGET)

# Assemble
$(BUILD_DIR)/main.o: $(SOURCES)
	@mkdir -p $(BUILD_DIR)
	$(AS) $(ASFLAGS) -c -o$(BUILD_DIR)/main.o main.s

# Link
$(TARGET): $(OBJECTS)
	$(CC) $(LDFLAGS) -o$(TARGET) $(OBJECTS)

# Clean build artifacts
clean:
	$(RM) $(BUILD_DIR)/*.hex $(BUILD_DIR)/*.elf $(BUILD_DIR)/*.map $(BUILD_DIR)/*.cmf $(BUILD_DIR)/*.o

.PHONY: all clean