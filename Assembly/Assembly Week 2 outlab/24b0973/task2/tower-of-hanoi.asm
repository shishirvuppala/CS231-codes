section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    push rbx
    mov rcx, 99

.stringify:
    mov rdx, 0
    mov rbx, 10
    div rbx

    add dl, '0'
    mov byte [buffer + rcx], dl

    sub rcx,1
    cmp rax,0
    jne .stringify
    
    mov rax,1
    mov rdi,1
    lea rsi, [buffer+rcx+1]
    mov rdx, 99
    sub rdx,rcx
    syscall

    pop rbx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
    push rbx

    mov r8, rdi
    mov bl,[rax]

    mov rax,1
    mov rdi,1
    lea rsi, [from_str]
    mov rdx, from_len
    syscall

    mov rax,1
    mov rdi,1
    mov byte [buffer], bl
    lea rsi, [buffer]
    mov rdx, 1
    syscall

    mov rax,1
    mov rdi,1
    lea rsi, [to_str]
    mov rdx, to_len
    syscall

    mov bl,[r8]

    mov rax, 1
    mov rdi, 1
    mov byte [buffer], bl
    mov byte [buffer+1],10
    lea rsi, [buffer]
    mov rdx, 2
    syscall

    pop rbx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
    mov r8, rdi
    mov r9, rsi ;from
    mov r10, rdx ;to
    mov r12, rcx ;aux
    
    cmp r8, 1
    jne .notone

    mov rax,1
    mov rdi,1
    lea rsi, [shifted_disk]
    mov rdx, shifted_len
    syscall

    mov rax,1
    call printNum

    mov rax, r9
    mov rdi, r10
    call printFromAndTo

    jmp .finish

.notone:
    mov rdi, r8
    dec rdi
    mov rsi, r9
    mov rdx, r12
    mov rcx, r10

    
    push r8
    push r9
    push r10
    push r12
    call hanoi
    pop r12
    pop r10
    pop r9
    pop r8

    mov rax,1
    mov rdi,1
    lea rsi, [shifted_disk]
    mov rdx, shifted_len
    syscall

    mov rax,r8
    call printNum

    mov rax, r9
    mov rdi, r10
    push r8
    call printFromAndTo
    pop r8

    mov rdi, r8
    dec rdi
    mov rsi, r12
    mov rdx, r10
    mov rcx, r9
    
    push r8
    push r9
    push r10
    push r12
    call hanoi
    pop r12
    pop r10
    pop r9
    pop r8
     
.finish:
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 20
    syscall

    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    ;rax has the number now

    mov rdi, rax
    mov rsi, a_rod
    mov rdx, b_rod
    mov rcx, c_rod
    call hanoi;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
