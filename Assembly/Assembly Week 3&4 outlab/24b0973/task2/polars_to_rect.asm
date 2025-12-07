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

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.1

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0
two dq 2.0
one dq 1.0
temp dq 0.0
;;;; Fill other constants needed
five dq 5.0
four dq 4.0
three dq 3.0
seven dq 7.0
onetwenty dq 120.0
fivekfourty dq 5040.0
twentyfour dq 24.0
sevenhundtwenty dq 720.0
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float   

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
    movq xmm5, [rdi+8]      ; r
    movq xmm6, [rdi+16]     ; theta
    
    movsd xmm0,xmm6
    push rdi
    push rsi
    call cos
    pop rsi
    pop rdi

    movsd xmm1, xmm5 ; r
    mulsd xmm1 , xmm0 ; rcosth
    movq [rsi+8],xmm1 
    
    movsd xmm0,xmm6
    push rdi
    push rsi
    call sin
    pop rsi
    pop rdi

    movsd xmm1, xmm5 ; r
    mulsd xmm1 , xmm0 ; rsinth
    movq [rsi+16],xmm1

    ret
;-------------------------------------------------

exp:
    movsd xmm3, [one] ;temp = 1
    ; rdi has power
    xor rcx, rcx;
    powerloop:
        cmp rcx, rdi
        jge endpowerloop

        mulsd xmm3, xmm0
        
        inc rcx
        jmp powerloop
    endpowerloop:
    movsd xmm0, xmm3
    ret
exp_loop:


;-------------------------------------------------
sin:
    movsd xmm4, xmm0
    movsd xmm3, xmm0 ;this will store the value of x
    ; -x^3/6
    movsd xmm0, xmm3;
    mov rdi, 3

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;

    divsd xmm0,[six];
    subsd xmm4, xmm0;
    ; +x^5/120
    movsd xmm0, xmm3;
    mov rdi, 5

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;

    divsd xmm0,[onetwenty];
    addsd xmm4, xmm0;
    
    ; -x^7/5040
    movsd xmm0, xmm3;
    mov rdi, 7

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;
    
    divsd xmm0,[fivekfourty];
    subsd xmm4,xmm0;

    movsd xmm0,xmm4
    ret
cos:
    ; 1
    movups xmm4, [one];
    movsd xmm3, xmm0 ;this will store the value of x
    ; -x^2/2
    movsd xmm0, xmm3;
    mov rdi, 2

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;
    
    divsd xmm0,[two];
    subsd xmm4, xmm0;
    ; +x^4/24
    movsd xmm0, xmm3;
    mov rdi, 4

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;

    divsd xmm0,[twentyfour];
    addsd xmm4, xmm0;
    ; -x^6/720
    movsd xmm0, xmm3;
    mov rdi, 6

    sub rsp, 16
    movsd [rsp], xmm3;
    call exp
    movsd xmm3, [rsp]
    add rsp, 16;

    divsd xmm0,[sevenhundtwenty];
    subsd xmm4,xmm0;

    movsd xmm0,xmm4
    ret
;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
