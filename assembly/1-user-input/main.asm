; This recreates the important basics of stdio
; Currently inputStart is never reset
; meaning this process can only read 1024 bytes in its lifetime
; Todo: Circular Buffer

%macro multiPush 1-*  ; require 1 or more params
  %rep  %0            ; repeat for number of params
    push %1           ; push just the first param
    %rotate 1         ; rotate the params so the second one is now first
  %endrep
%endmacro

%macro multiPop 1-*
  %rep  %0
    pop %1
    %rotate 1
  %endrep
%endmacro


section .bss
inputBuffer resb 1024
input1      resb 128


section .data

inputStart dq 0
inputEnd   dq 0 ; will remain 1 ahead of actual end
inputSize  dq 1024

message    db 10, "Input: "
length     dq 8

message2   db 10, "Printing Input:", 10, 10
length2    dq 18

inputLength1 dq 128


section .text

global _start
_start:
  mov rdi, message
  mov rsi, [length]
  call print

  mov rdi, input1
  mov rsi, [inputLength1]
  call readLine
  mov r12, rax

  mov rdi, message2
  mov rsi, [length2]
  call print

  mov rdi, input1 
  mov rsi, r12
  call print


  mov rdi, message
  mov rsi, [length]
  call print

  mov rdi, input1
  mov rsi, [inputLength1]
  call readLine
  mov r12, rax

  mov rdi, message2
  mov rsi, [length2]
  call print

  mov rdi, input1 
  mov rsi, r12
  call print


  ; Exit
  mov rax, 60
  mov rdi, 0
  syscall
  hlt


; write buffer with count to stdout
print:
  mov r10, rdi ; arg1 = &buffer
  mov r11, rsi ; arg2 = count

  mov rax, 1   ; write
  mov edi, 1   ; stdout
  mov rsi, r10 ; arg1
  mov rdx, r11 ; arg2

  syscall
  ret


; returns one line or a buffer upto count unless EOF
readLine:
  ; rdi ; arg1 = &buffer
  ; rsi ; arg2 = count

  mov r11, rsi

  mov rcx, 0

  mov rsi, [inputStart]

  .loopStart:
    ; if count reached 0 then exit
    cmp r11, 0
    jz .exit

    ; check if input buffer is empty by comparing input start and end
    mov r8, [inputEnd]
    cmp r8, [inputStart]
    jne .inputAvailable


    ; if input buffer empty, then call read, if read returns error, empty or EOF then return
    multiPush rdi, rsi, rcx, r8, r9, r11
    call read
    multiPop  r11, r9, r8, rcx, rsi, rdi

    ; if read negative (error) or zero (EOF / no input) then return
    test rax, rax
    jle .exit


    .inputAvailable:

    ; move between source and dest via temp register
    mov r9b,  byte [inputBuffer + rsi]
    mov byte [rdi], r9b

    ; increment source and destination pointers
    inc rsi
    inc rdi

    ; increase read count and consume inputBuffer
    inc rcx
    inc qword [inputStart]

    dec r11

    ; if character = \n then exit
    cmp r9b, 10
    je .exit

    jmp .loopStart

  .exit:
  mov rax, rcx ; return value = byte read count
  ret


; attempt to fill internal buffer with text unless EOF
read:
  mov rax, 0 ; read
  mov edi, 0 ; stdin

  ; buffer offset by starting position
  mov rsi, inputBuffer
  add rsi, [inputEnd]

  ; count (remaining space) = inputSize - inputEnd [inputEnd is 1 ahead of last byte]
  mov rdx, [inputSize]
  sub rdx, [inputEnd]

  syscall

  ; -ve rax (syscall return value) means error
  cmp rax, 0
  js .exit

  ; update the inputEnd
  add qword [inputEnd], rax

  ; rax = number of bytes read
  .exit:
  ret

