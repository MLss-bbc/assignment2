; register_analyzer.asm
; NASM x86-64, SASM (Settings -> Build -> x64)
; Registers, addressing modes, processor flags, bitwise operations

default rel                     ; RIP-relative memory access
global main

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    indirect_value  resq 1
    direct_value    resq 1
    indexed_value   resq 1
    second_value    resq 1
    third_value     resq 1
    fifth_value     resq 1

    result_and      resb 1
    result_or       resb 1
    result_xor      resb 1
    result_not      resb 1

section .text
main:
    mov     rbp, rsp                ; for correct debugging in SASM
    push    rbx                     ; RBX is callee-saved (RSP decreases by 8)

; ===== 1. Register operations =====
    ; Task 1: register assignment
    mov     rax, [value_a]          ; RAX = 100
    mov     rbx, [value_b]          ; RBX = 250
    mov     rcx, [value_c]          ; RCX = 500
    mov     al,  [byte_data]        ; AL = 0x3A (replaces low byte of RAX)
    mov     dx,  [word_data]        ; DX = 0x1234
    nop                             ; [BP1]

    ; Task 2: register relationships
    mov     rax, 0x123456789ABCDEF0 ; EAX=9ABCDEF0 AX=DEF0 AH=DE AL=F0
    nop                             ; [BP2]
    mov     al, 0x55                ; RAX = 0x123456789ABCDE55
    nop                             ; [BP3]
    mov     ax, 0x1122              ; RAX = 0x123456789ABC1122
    nop                             ; [BP4]
    mov     eax, 0xAABBCCDD         ; RAX = 0x00000000AABBCCDD (upper half cleared)
    nop                             ; [BP5]

    mov     rbx, 0x123456789ABCDEF0 ; inspect RBX, EBX, BX, BH, BL
    mov     rcx, 0x123456789ABCDEF0 ; inspect RCX, ECX, CX, CH, CL
    mov     rdx, 0x123456789ABCDEF0 ; inspect RDX, EDX, DX, DH, DL
    nop                             ; [BP6]

; ===== 2. Addressing modes =====
    ; Part A: register and immediate addressing
    mov     rax, rbx                ; register: RAX <- RBX
    mov     rcx, 100                ; immediate: RCX <- 100
    mov     rdx, 0x1234             ; immediate: RDX <- 0x1234
    nop                             ; [BP7]

    ; Part B, task 1: direct addressing
    mov     rax, [numbers]          ; RAX = numbers[0] = 10
    mov     [direct_value], rax

    ; Task 2: register indirect addressing
    lea     rbx, [numbers]          ; RBX = address of the array
    mov     rax, [rbx]              ; RAX = 10
    mov     [indirect_value], rax

    ; Task 3: based-indexed addressing
    mov     rcx, 2                  ; index
    mov     rax, [rbx + rcx*8]      ; RAX = numbers[2] = 30
    mov     [indexed_value], rax
    nop                             ; [BP8]

    ; Task 4: displacement and indexed addressing
    mov     rax, [rbx + 8]          ; base + displacement: numbers[1] = 20
    mov     [second_value], rax

    mov     rcx, 1
    mov     rax, [rbx + rcx*8 + 8]  ; base + index*scale + disp: numbers[2] = 30
    mov     [third_value], rax

    mov     rcx, 4
    mov     rax, [rbx + rcx*8]      ; base + index*scale: numbers[4] = 50
    mov     [fifth_value], rax
    nop                             ; [BP9]

; ===== 3. Processor flags =====
    ; Zero Flag
    mov     rax, 25
    sub     rax, 25                 ; ZF=1 CF=0 SF=0 OF=0
    nop                             ; [BP10]

    ; Carry Flag and Sign Flag
    mov     ax, 3
    sub     ax, 5                   ; AX=0xFFFE, ZF=0 CF=1 SF=1 OF=0
    nop                             ; [BP11]

    ; Overflow Flag
    mov     al, 127
    add     al, 1                   ; AL=0x80, ZF=0 CF=0 SF=1 OF=1
    nop                             ; [BP12]

; ===== 4. Bitwise operations =====
    mov     al, [bit_a]
    and     al, [bit_b]             ; AL = 0x0C
    mov     [result_and], al
    nop                             ; [BP13]

    mov     al, [bit_a]
    or      al, [bit_b]             ; AL = 0x3F
    mov     [result_or], al
    nop                             ; [BP14]

    mov     al, [bit_a]
    xor     al, [bit_b]             ; AL = 0x33
    mov     [result_xor], al
    nop                             ; [BP15] note EFLAGS here

    mov     al, [bit_a]
    not     al                      ; AL = 0xC3, flags unchanged
    mov     [result_not], al
    nop                             ; [BP16] compare EFLAGS with BP15

    pop     rbx                     ; restore RBX
    xor     eax, eax                ; return 0
    ret
