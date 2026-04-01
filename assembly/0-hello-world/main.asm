section .data

message db "Hello World!", 10 ; 10 (0x0A) = \n
length  dq 13


section .text

global _start
_start:
  ; write message to stdout
  mov rax, 1        ; syscall: write  = 1
  mov edi, 1        ; fd:      stdout = 1
  mov rsi, message  ; buffer:  &message
  mov rdx, [length] ; count:   length
  syscall

  ; exit successfully
  mov rax, 60 ; syscall: exit
  mov edi, 0  ; code
  syscall

