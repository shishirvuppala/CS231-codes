section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

label_add db "Testing Addition",0
label_sub db "Testing subtraction",0
label_mul db "Testing Multiplication", 0
label_recip db "Testing Reciprocal", 0

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx
    global main

main:
    push rbp

    ; --- Test: Addition ---
    lea rdi, [complex2]
    lea rsi, [complex1]
    lea rdx, [temp_cmplx]
    call add_cmplx
    lea rdi, [label_add]
    lea rsi, [temp_cmplx]
    call print_cmplx  ; Expect 2.5 1.5

    ; --- Test: Subtraction ---
    lea rdi, [complex2]
    lea rsi, [complex1]
    lea rdx, [temp_cmplx]
    call sub_cmplx
    lea rdi, [label_sub]
    lea rsi, [temp_cmplx]
    call print_cmplx  ; Expect 2.5 1.5

    ; --- Test: Multiplication ---
    lea rdi, [complex2]
    lea rsi, [complex1]
    lea rdx, [temp_cmplx]
    call mul_cmplx
    lea rdi, [label_mul]
    lea rsi, [temp_cmplx]
    call print_cmplx  ; Expect -6.500000 12.750000

    ; --- Test: Reciprocal ---
    lea rdi, [complex1]
    lea rsi, [temp_cmplx]
    call recip_cmplx
    lea rdi, [label_recip]
    lea rsi, [temp_cmplx]
    call print_cmplx  ; Reciprocal of (1 + 2.5i) = (0.137931 -0.344828i)

    pop rbp
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall

add_cmplx:
    push rdx

    movq xmm0, qword [rsi+8]
    movq xmm1, qword [rdi+8]
    addsd xmm0, xmm1

    movq [rdx+8],xmm0
    movq xmm0, qword [rsi+16]
    movq xmm1, qword [rdi+16]
    addsd xmm0, xmm1

    movq [rdx+16],xmm0
    
    pop rdx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to input three addresses of complex numbers subtract the complexes at the first two addresses and 
; write the result into the thrid address (source1,source2,destination) => write (source1 + source2) into destination
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
sub_cmplx:
    push rdx

    movq xmm0, qword [rsi+8]
    movq xmm1, qword [rdi+8]
    subsd xmm0, xmm1

    movq [rdx+8],xmm0
    movq xmm0, qword [rsi+16]
    movq xmm1, qword [rdi+16]
    subsd xmm0, xmm1

    movq [rdx+16],xmm0
    
    pop rdx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to input three addresses of complex numbers subtract the complexes at the first two addresses and 
; write the result into the thrid address (source1,source2,destination) => write (source1 - source2) into destination
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
mul_cmplx:
    push rdx

    ;imaginary part
    movq xmm0, qword [rsi+8]
    movq xmm1, qword [rdi+16]
    mulsd xmm0,xmm1
    movq xmm3,xmm0

    movq xmm0, qword [rdi+8]
    movq xmm1, qword [rsi+16]
    mulsd xmm0,xmm1
    addsd xmm3,xmm0

    movq [rdx+16],xmm3
    ; real part
    movq xmm0, qword [rsi+8]
    movq xmm1, qword [rdi+8]
    mulsd xmm0,xmm1
    movq xmm3,xmm0

    movq xmm0, qword [rdi+16]
    movq xmm1, qword [rsi+16]
    mulsd xmm0,xmm1
    subsd xmm3,xmm0

    movq [rdx+8],xmm3
    
    pop rdx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to input three addresses of complex numbers multiply the complexes at the first two addresses and 
; write the result into the thrid address
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
recip_cmplx:
    push rbp
    movq xmm0, [rdi+8]
    movq xmm1, [rdi+16]

    mulsd xmm0,xmm0
    mulsd xmm1,xmm1

    movsd xmm2, xmm0
    addsd xmm2, xmm1

    movq xmm0, [rdi+8]
    movq xmm1, [rdi+16]

    divsd xmm0, xmm2
    divsd xmm1, xmm2

    movsd xmm2,xmm1
    mov rbp, 0
    movq xmm1, rbp

    subsd xmm1,xmm2

    movq [rsi+8], xmm0
    movq [rsi+16], xmm1
    
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to input two addresses of complex numbers find reciprocal of the complex at the first address and 
; write the result into the second address (source1,destination) => write (1/source1) into destination
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
section .note.GNU-stack noalloc noexec nowrite progbits