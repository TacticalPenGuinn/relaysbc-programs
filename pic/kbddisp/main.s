; Keyboard / display microcontroller
; Copyright (C) 2013 Joseph H. Allen
; Licensed under GNU General Public License, version 2 or later.

; Converted for XC8 pic-as assembler

; Configuration for PIC16F720
#include <xc.inc>

; Configuration bits
__CONFIG _CONFIG1, _FOSC_INTOSCIO & _WDTEN_OFF

; Define memory for variables
PSECT udata
GLOBAL digit, vidram, tmp, tmp1, tmp2, tmp3, tmp4, cursor
GLOBAL bounce, bounce1, keydown, bdelay, saved_w, saved_status, saved_pclath, saved_fsr

digit:      DS  1   ; Current digit illuminated
vidram:     DS  10  ; Video RAM (10 bytes)
tmp:        DS  1
tmp1:       DS  1
tmp2:       DS  1
tmp3:       DS  1
tmp4:       DS  1
cursor:     DS  1   ; Cursor
bounce:     DS  6   ; Most recently read key value
bounce1:    DS  6   ; Second most recently read key value
keydown:    DS  6   ; Current key state
bdelay:     DS  1   ; Debounce delay
saved_w:    DS  1   ; Context save for interrupt (in shared memory)
saved_status: DS 1
saved_pclath: DS 1
saved_fsr:    DS  1

; Code section
PSECT resetVec, class=CODE, delta=2
rstvec:
    bra run

; Interrupt vector
PSECT intVec, class=CODE, delta=2
    ; Save context
    movwf saved_w
    swapf STATUS, W
    movwf saved_status
    movf  PCLATH, W
    movwf saved_pclath
    movf  FSR, W
    movwf saved_fsr

irqloop:
    call  irq_uart_ne
    btfsc STATUS, Z
    bra   irqdone
    call  irq_uart_rx
    call  keyevent2
    bra   irqloop

irqdone:
    ; Restore context
    movf  saved_fsr, W
    movwf FSR
    movf  saved_pclath, W
    movwf PCLATH
    swapf saved_status, W
    movwf STATUS
    swapf saved_w, F
    swapf saved_w, W
    retfie

; Main program
PSECT code
run:
    movlw 0xFF
    movwf PORTC
    clrf  TRISC        ; PORTC as output (segments)
    movlw 0xFF
    movwf TRISA        ; PORTA as input (columns)
    clrf  ANSELA       ; Disable analog inputs on PORTA
    clrf  PORTB
    movlw 0x2F
    movwf TRISB        ; PORTB: RB4 input, RB5/RB6/RB7 outputs
    clrf  ANSELB       ; Disable analog inputs on PORTB

    ; Initialize UART
    call  uart_init

    ; Clear bounce arrays
    movlw bounce
    movwf FSR
    movlw 6
    movwf tmp
    call  memclr
    movlw bounce1
    movwf FSR
    movlw 6
    movwf tmp
    call  memclr
    movlw keydown
    movwf FSR
    movlw 6
    movwf tmp
    call  memclr
    clrf  bdelay

    ; Clear cursor
    clrf  cursor

    ; Enable serial port interrupts
    bsf   PIE1, RCIE
    bsf   INTCON, PEIE
    bsf   INTCON, GIE

    ; Clear video RAM
    movlw 0x10
    movwf vidram
    movwf vidram+1
    movwf vidram+2
    movwf vidram+3
    movwf vidram+4
    movwf vidram+5
    movwf vidram+6
    movwf vidram+7
    movwf vidram+8
    movwf vidram+9

    ; Reset 74HC4017
    movlw 0x10
    movwf PORTB
    call  short
    movlw 0x00
    movwf PORTB
    nop
    clrf  digit
    bra   entry

; Main loop
mainloop:
    movf  bdelay, W
    btfss STATUS, Z
    bra   noscan

    ; Keyboard scan
    movlw 6
    subwf digit, W
    btfsc STATUS, C
    bra   noscan

    ; Read keypad
    movf  PORTA, W
    movwf tmp
    movwf tmp1
    andlw 0x07
    movwf tmp
    movf  tmp1, W
    andlw 0x10
    rrf   tmp1, F
    iorwf tmp, F

    ; Save result in debounce array
    movlw bounce
    addwf digit, W
    movwf FSR
    movf  tmp, W
    movwf INDF

    ; Check if scan complete
    movlw 5
    subwf digit, W
    btfss STATUS, Z
    bra   noscan

    ; Debounce logic
    clrf  tmp2
bloop:
    movlw bounce1
    addwf tmp2, W
    movwf FSR
    movf  INDF, W
    movwf tmp
    movlw bounce
    addwf tmp2, W
    movwf FSR
    xorwf INDF, W
    movwf tmp
    comf  tmp, F
    movlw bounce
    addwf tmp2, W
    movwf FSR
    movf  INDF, W
    movwf tmp1
    movlw keydown
    addwf tmp2, W
    movwf FSR
    xorwf INDF, W
    andwf tmp, W
    movwf tmp1
    comf  tmp1, F
    movlw keydown
    addwf tmp2, W
    movwf FSR
    andwf INDF, F
    comf  tmp1, F
    movlw bounce
    addwf tmp2, W
    movwf FSR
    movf  INDF, W
    andwf tmp1, W
    movwf tmp
    movlw keydown
    addwf tmp2, W
    movwf FSR
    iorwf INDF, F

    ; Process key events
    movf  tmp2, W
    movwf tmp3
    rlf   tmp3, F
    rlf   tmp3, F
    rlf   tmp3, F
    btfsc tmp1, 0
    call  keyevent_bit0
trybit1:
    incf  tmp3, F
    incf  tmp3, F
    rrf   tmp1, F
    rrf   tmp, F
    btfsc tmp1, 0
    call  keyevent_bit1
trybit2:
    incf  tmp3, F
    incf  tmp3, F
    rrf   tmp1, F
    rrf   tmp, F
    btfsc tmp1, 0
    call  keyevent_bit2
trybit3:
    incf  tmp3, F
    incf  tmp3, F
    rrf   tmp1, F
    rrf   tmp, F
    btfsc tmp1, 0
    call  keyevent_bit3
nomore:
    incf  tmp2, F
    movlw 6
    subwf tmp2, W
    btfss STATUS, Z
    bra   bloop

    ; Transfer bounce to bounce1
    movff bounce+0, bounce1+0
    movff bounce+1, bounce1+1
    movff bounce+2, bounce1+2
    movff bounce+3, bounce1+3
    movff bounce+4, bounce1+4
    movff bounce+5, bounce1+5

noscan:
    movlw 0xFF
    movwf PORTC
    nop
    movlw 0x40
    movwf PORTB
    call  short
    movlw 0x00
    movwf PORTB
    nop
    incf  digit, F
    movlw 0x0A
    subwf digit, W
    btfss STATUS, Z
    bra   skip
    clrf  digit
    incf  bdelay, F
    movlw 0x03
    subwf bdelay, W
    btfss STATUS, Z
    bra   skip
    clrf  bdelay
skip:
    movlw vidram
    addwf digit, W
    movwf FSR
    movf  INDF, W
    movwf tmp
    call  font_lookup
    movwf PORTC
entry:
    call  dly
    bra   mainloop

keyevent_bit0:
    btfss tmp, 0
    bra   trybit1
    movf  tmp3, W
    call  keyevent
    bra   trybit1

keyevent_bit1:
    btfss tmp, 0
    bra   trybit2
    movf  tmp3, W
    call  keyevent
    bra   trybit2

keyevent_bit2:
    btfss tmp, 0
    bra   trybit3
    movf  tmp3, W
    call  keyevent
    bra   trybit3

keyevent_bit3:
    btfss tmp, 0
    bra   nomore
    movf  tmp3, W
    call  keyevent
    bra   nomore

keyevent:
    call  keytab_lookup
    movwf arg1
    call  uart_tx
    return

keyevent1:
    movff vidram+7, vidram+9
    movff vidram+6, vidram+8
    movff vidram+5, vidram+7
    movff vidram+4, vidram+6
    movff vidram+3, vidram+5
    movff vidram+2, vidram+4
    movff vidram+1, vidram+3
    movff vidram+0, vidram+2
    movf  tmp3, W
    andlw 0x0F
    movwf vidram+0
    swapf tmp3, W
    andlw 0x0F
    movwf vidram+1
    return

keyevent2:
    movlw 0x0D
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   key_1
    clrf  cursor
    return
key_1:
    movlw 0x08
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   key_2
    decf  cursor, F
    movlw 0xFF
    subwf cursor, W
    btfss STATUS, Z
    bra   key_1_skip
    movlw 0x09
    movwf cursor
key_1_skip:
    return
key_2:
    movlw 0x20
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   key_3
    movlw 0x10
    movwf irq_rtn
    bra   key_type
key_3:
    movlw 0x30
    subwf irq_rtn, W
    btfsc STATUS, C
    bra   key_4
    movlw 0x39
    subwf irq_rtn, W
    btfss STATUS, C
    bra   key_4
    movlw 0x30
    subwf irq_rtn, F
    bra   key_type
key_4:
    movlw 0x61
    subwf irq_rtn, W
    btfsc STATUS, C
    bra   key_5
    movlw 0x66
    subwf irq_rtn, W
    btfss STATUS, C
    bra   key_5
    movlw 0x0A - 0x61
    addwf irq_rtn, F
    bra   key_type
key_5:
    movlw 0x40
    subwf irq_rtn, W
    btfsc STATUS, C
    bra   key_6
    movlw 0x49
    subwf irq_rtn, W
    btfss STATUS, C
    bra   key_6
    movlw 0x40
    subwf irq_rtn, W
    movwf cursor
    return
key_6:
    movlw 0x2D
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   key_7
    movlw 0x11
    movwf irq_rtn
key_type:
    movlw vidram + 9
    subwf cursor, W
    movwf FSR
    movf  irq_rtn, W
    movwf INDF
bumpup:
    incf  cursor, F
    movlw 0x0A
    subwf cursor, W
    btfss STATUS, C
    bra   cursor_ok
    clrf  cursor
cursor_ok:
    return
key_7:
    movlw 0x2E
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   key_8
    decf  cursor, F
    movlw 0xFF
    subwf cursor, W
    btfss STATUS, Z
    bra   cursor_over
    movlw 0x09
    movwf cursor
cursor_over:
    movlw vidram + 9
    subwf cursor, W
    movwf FSR
    movlw 0x20
    xorwf INDF, F
    bra   bumpup
key_8:
    movlw 0x7F
    subwf irq_rtn, W
    btfss STATUS, Z
    bra   cursor_ok
    decf  cursor, F
    movlw 0xFF
    subwf cursor, W
    btfss STATUS, Z
    bra   cursor_over1
    movlw 0x09
    movwf cursor
cursor_over1:
    movlw vidram + 9
    subwf cursor, W
    movwf FSR
    movlw 0x10
    movwf INDF
    return

memclr:
    clrf  INDF
    incf  FSR, F
    decfsz tmp, F
    bra   memclr
    return

dly:
    movlw 0x01
    movwf r2
outer:
    movlw 0x00
    movwf r1
inner:
    nop
    nop
    decfsz r1, F
    bra   inner
    decfsz r2, F
    bra   outer
    return

short:
    nop
    nop
    nop
    return

; Placeholder for UART routines (assuming defined in uart.inc)
uart_init:
    return
uart_tx:
    return
uart_rx:
    return
uart_ne:
    return
irq_uart_ne:
    return
irq_uart_rx:
    return

; Font lookup table
PSECT fontTable, class=CODE, delta=2
font_lookup:
    movwf tmp4
    movlw low(font_table)
    addwf tmp4, W
    movwf FSR
    movlw high(font_table)
    btfsc STATUS, C
    incf  WREG, W
    movwf PCLATH
    movf  INDF, W
    return

font_table:
    db 0xC0, 0xF9, 0xA4, 0xB0, 0x99, 0x92, 0x82, 0xF8
    db 0x80, 0x98, 0x88, 0x83, 0xC6, 0xA1, 0x86, 0x8E
    db 0xFF, 0xBF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
    db 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
    db 0x40, 0x79, 0x24, 0x30, 0x19, 0x12, 0x02, 0x78
    db 0x00, 0x18, 0x08, 0x03, 0x46, 0x21, 0x06, 0x0E
    db 0x7F, 0x3F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F
    db 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F

; Key lookup table
PSECT keyTable, class=CODE, delta=2
keytab_lookup:
    movwf tmp4
    movlw low(key_table)
    addwf tmp4, W
    movwf FSR
    movlw high(key_table)
    btfsc STATUS, C
    incf  WREG, W
    movwf PCLATH
    movf  INDF, W
    return

key_table:
    db 0x83, 0x03, 0x8E, 0x0E, 0x86, 0x06, 0x89, 0x09
    db 0x95, 0x15, 0x94, 0x14, 0x96, 0x16, 0x97, 0x17
    db 0x8C, 0x0C, 0x8D, 0x0D, 0x8B, 0x0B, 0x8A, 0x0A
    db 0x82, 0x02, 0x8F, 0x0F, 0x85, 0x05, 0x88, 0x08
    db 0x81, 0x01, 0x80, 0x00, 0x84, 0x04, 0x87, 0x07
    db 0x91, 0x11, 0x90, 0x10, 0x92, 0x12, 0x93, 0x13

    END