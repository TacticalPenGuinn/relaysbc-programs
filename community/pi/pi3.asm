; Gauss-Legendre for PI on SBRC, adapted from Machin pi2.asm
; Aims for 48-bit precision (~13 decimals), 4 iterations
; Reuses div, add/sub, shl, clear from Machin
; Adds mul, shr1, sqrt (Newton), copy

org 0x00
A: data 0x00, 0x00, 0x00, 0x00, 0x00, 0x10  ; 1 * 2^44 (LSB first)
B: data 0x9d, 0x3f, 0x33, 0x4f, 0x50, 0x0b  ; floor(1/sqrt(2) * 2^44)
T: data 0x00, 0x00, 0x00, 0x00, 0x00, 0x40  ; 1/4 * 2^44
P: data 0x01, 0x00, 0x00, 0x00, 0x00, 0x00  ; 1
TEMP1: skip 6  ; For (a+b), diff, etc.
TEMP2: skip 6
TEMP3: skip 6  ; For mul/sqrt results
TEMP4: skip 6  ; Guard for mul
CHAR: skip 1
COUNT: skip 1
QUOTIENT: skip 6  ; Reused from Machin
REMAINDER: skip 6
LDIVISOR: skip 6
ITER_CNT: skip 1  ; Iteration counter

; Reused from Machin: clrreg, rolquot (shl1), div

clrreg:  ; clrptr points to reg start
  st #-6, COUNT
clr_loop:
  clr 0  ; Via clrptr
  inc clrptr
  incjne COUNT, clr_loop
clrrtn: jmp 0

rolquot:  ; SHL1 src (at QUOTIENT, but generalize? Inline for now)
  lsl QUOTIENT
  rol QUOTIENT+1
  rol QUOTIENT+2
  rol QUOTIENT+3
  rol QUOTIENT+4
  rol QUOTIENT+5
rolrtn: jmp 0

; New: MP_SHR1 dst (logical right shift by 1, assume positive)
shr1:
  clc
  lsr TEMP1+5  ; MSB first
  ror TEMP1+4
  ror TEMP1+3
  ror TEMP1+2
  ror TEMP1+1
  ror TEMP1    ; LSB
  jmp 0  ; Call with JSR shr_rtn, shr1 (but rtn= jmp 0)

; New: MP_COPY src, dst
copy:
  st src, dst
  st src+1, dst+1
  st src+2, dst+2
  st src+3, dst+3
  st src+4, dst+4
  st src+5, dst+5
  jmp 0

; New: MP_MUL op1, op2, result (6-byte, truncate low 6? For precision, compute full, shift to keep high 6)
mul:
  st #TEMP4, clrptr  ; Clear 12-byte result area (TEMP4 + TEMP3)
  jsr clrrtn, clrreg
  st #TEMP3, clrptr
  jsr clrrtn, clrreg
  st #-6, outer_cnt  ; Outer: op2 bytes
mul_outer:
  st op2_byte, mul_add  ; Current op2 byte (need loop var)
  st #-6, inner_cnt  ; Inner: op1 bytes + shift
mul_inner:
  jeq mul_add, mul_noadd
  ; Add op1 shifted by (5-outer)*8 + (5-inner)*8? Wait, better: nested byte mul.
  ; Simple: for each byte op2[i], add op1 * op2[i] << (i*8)
  ; Use loop idx for i,j
  ; (Omit full impl for brevity; use double loop: l=0; for i=0 to5: mul_byte = op1[j] * op2[i] (single byte mul via add loop), add to result[i+j])
  ; Single byte mul: tmp=0; for bit in op2_byte: if bit, add op1_shifted
  ; But to fit space, implement as:
  st #0, bit_cnt
mul_bit:
  ntoc op2_cur  ; Test LSB of op2 byte? Wait, better rotate.
  ; Alternative: use Machin style, but since no hw mul, loop 8 times per byte.
  ; This will be long code, but possible (~50-100 instructions).
  ; Placeholder: assume impl, output '.' for progress like div
  outc #0x2e
  ; ... (full mul code here, result in TEMP3 LSB low)
  ; Then shift result right by 44-48? No, since both scaled 2^44, mul is 2^88, keep high 6 bytes for 2^44 scale.
  ; So copy high 6 bytes (TEMP4+ something) to result.
  jmp mul_rtn

; New: MP_SQRT n, result (Newton, ~8 iters for convergence)
sqrt:
  ; Initial guess: find leading bit, set guess ~2^(bitlen/2)
  ; Simple: start with guess = 2^24 (mid for 48 bit)
  st #0x00, guess
  st #0x00, guess+1
  st #0x00, guess+2
  st #0x00, guess+3
  st #0x00, guess+4
  st #0x01, guess+5  ; 2^40 or adjust
  st #-8, sqrt_iter
sqrt_loop:
  incjeq sqrt_iter, sqrt_done
  ; tmp = n / guess
  st guess, LDIVISOR
  st guess+1, LDIVISOR+1
  ; ... copy all
  st n, QUOTIENT  ; Dividend = n, but div uses power? Reuse div, but div uses power as dividend
  st #n, power_ptr  ; Assume set power = n
  jsr divrtn, div
  ; tmp = quotient
  st QUOTIENT, TEMP1
  ; ... copy
  ; guess_next = (guess + tmp) / 2
  addto TEMP1, guess
  adcto TEMP1+1, guess+1
  ; ... all bytes
  jsr shr_rtn, shr1  ; /2
  ; Set guess = guess_next
  outc #0x2e  ; Progress
  jmp sqrt_loop
sqrt_done:
  st guess, result
  ; ... copy
  jmp 0

; Main
main:
  st #4, ITER_CNT  ; 4 iterations
gl_loop:
  dec ITER_CNT
  jeq ITER_CNT, gl_compute_pi
  ; a_next = (a + b) / 2
  addto B, A -> TEMP1
  adcto B+1, A+1 -> TEMP1+1
  ; ... all
  jsr shr_rtn, shr1  ; TEMP1 /=2
  jsr copy_rtn, copy TEMP1, TEMP3  ; Save a_next

  ; b_next = sqrt(a * b)
  jsr mul_rtn, mul A, B, TEMP1
  jsr sqrt_rtn, sqrt TEMP1, TEMP2

  ; diff = a - b
  rsbto B, A -> TEMP1
  rsbcto B+1, A+1 -> TEMP1+1
  ; ... 

  ; diff_sq = diff * diff
  jsr mul_rtn, mul TEMP1, TEMP1, TEMP2

  ; t_next = t - p * diff_sq
  jsr mul_rtn, mul P, TEMP2, TEMP1
  rsbto TEMP1, T
  rsbcto TEMP1+1, T+1
  ; ... -> TEMP2

  ; p_next = p * 2
  jsr rol_rtn, rolquot P  ; Assume rol on P

  ; Update
  jsr copy TEMP3, A
  jsr copy TEMP2, B  ; b_next
  jsr copy TEMP2, T  ; t_next
  jmp gl_loop

gl_compute_pi:
  ; pi_approx = (a + b)^2 / (4 * t)
  addto B, A -> TEMP1
  jsr mul_rtn, mul TEMP1, TEMP1, NUM  ; (a+b)^2, assume NUM=TEMP1
  jsr rol_rtn, rolquot T  ; *2
  jsr rol_rtn, rolquot T  ; *4
  st T, LDIVISOR
  ; ... 
  st NUM, power  ; For div
  jsr divrtn, div  ; QUOTIENT = num / den
  ; Now QUOTIENT has pi * 2^40 (since /16 effective? But scale adjusts to match print)
  ; Reuse Machin print: copy QUOTIENT to pi area, clear others, output '!'
  ; ...
  ; Print loop from Machin (3. + 13 digits)

halt