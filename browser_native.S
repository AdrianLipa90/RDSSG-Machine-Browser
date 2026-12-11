# Native fixed graph field readout: V2 Volume36.field, both branches.
.include "hotel_cycle_native.S"
.section .rodata
br_flag: .asciz "--rdssg-field"
br_fail: .asciz "BLOCKED: RDSSG graph or fixture domain"
br_fmt: .asciz "MODES=%lu PLUS=(%.17g,%.17g) MINUS=(%.17g,%.17g)\n"
br_g:
.incbin "RDSSG_MACHINE_FIELD_V0_1.pnv"
br_gend:
.align 32
br_offset: .double .14,.26,-.13,0
br_a: .double 1.8
br_b: .double .15
br_c: .double .65
br_d: .double .35
br_e: .double .28
br_f: .double .035
br_bound: .double 1e100
.section .bss
.align 32
br_data: .skip 329
br_graph: .skip 4096
br_q: .skip 288
br_xyz: .skip 32
br_acc: .skip 32
.section .text
.global browser_dispatch
browser_dispatch:
 push rbx
 mov rbx,rsi
 mov rdi,[rbx+8]
 lea rsi,[rip+br_flag]
 call strcmp@PLT
 test eax,eax
 jz .Lbr_start
 mov rsi,rbx
 mov edi,4
 pop rbx
 jmp hotel_native_dispatch
.Lbr_start:
 mov rdi,[rbx+16]
 lea rsi,[rip+br_graph]
 mov edx,4096
 call hc_read_file
 cmp rax,br_gend-br_g
 jne .Lbr_bad
 lea rdi,[rip+br_graph]
 lea rsi,[rip+br_g]
 mov edx,br_gend-br_g
 call memcmp@PLT
 test eax,eax
 jnz .Lbr_bad
 # Fixture: count u64, point xyz and t f64, 36 f64 lanes. Not wire ABI.
 mov rdi,[rbx+24]
 lea rsi,[rip+br_data]
 mov edx,329
 call hc_read_file
 cmp rax,328
 jne .Lbr_bad
 mov rax,[rip+br_data]
 cmp rax,1
 jb .Lbr_bad
 cmp rax,12
 ja .Lbr_bad
 # Finite values and exact zero padding. Source modes remain explicit.
 lea rdi,[rip+br_data+8]
 xor ecx,ecx
 mov rdx,0x7ff0000000000000
.Lbr_finite:
 mov rax,[rdi+rcx*8]
 and rax,rdx
 cmp rax,rdx
 je .Lbr_bad
 mov rax,[rdi+rcx*8]
 btr rax,63
 cmp rax,[rip+br_bound]
 ja .Lbr_bad
 inc ecx
 cmp ecx,40
 jb .Lbr_finite
 mov rcx,[rip+br_data]
 lea rcx,[rcx+rcx*2]
 lea rdi,[rip+br_data+40]
.Lbr_pad:
 cmp rcx,36
 jae .Lbr_ready
 mov rax,[rdi+rcx*8]
 shl rax,1
 jnz .Lbr_bad
 inc rcx
 jmp .Lbr_pad
.Lbr_ready:
 # Aligned padded query vector. Copy source carrier unchanged.
 vmovupd ymm0,[rip+br_data+8]
 vxorpd ymm1,ymm1,ymm1
 vblendpd ymm0,ymm0,ymm1,8
 vmovupd [rip+br_xyz],ymm0
 lea rsi,[rip+br_data+40]
 lea rdi,[rip+br_q]
 mov ecx,36
 rep movsq
 vxorpd ymm0,ymm0,ymm0
 vmovupd [rip+br_acc],ymm0
 vzeroupper
 xor ebx,ebx
.Lbr_loop:
 mov edi,ebx
 call br_mode
 test eax,eax
 jz .Lbr_bad
 inc ebx
 cmp rbx,[rip+br_data]
 jb .Lbr_loop
 mov rsi,[rip+br_data]
 cvtsi2sd xmm4,rsi
 movsd xmm0,[rip+br_acc]
 movsd xmm1,[rip+br_acc+8]
 movsd xmm2,[rip+br_acc+16]
 movsd xmm3,[rip+br_acc+24]
 divsd xmm0,xmm4
 divsd xmm1,xmm4
 divsd xmm2,xmm4
 divsd xmm3,xmm4
 lea rdi,[rip+br_fmt]
 mov eax,4
 call printf@PLT
 xor eax,eax
 pop rbx
 ret
.Lbr_bad:
 vzeroupper
 lea rdi,[rip+br_fail]
 call puts@PLT
 mov eax,23
 pop rbx
 ret
# One mode j: k=1.8*q/(.15+norm(q))+offset, phase=k.xyz+q[j],
# weight=.65+.35*cos(q_mode[1]), omega=.28+.035*j. All in V2 units.
# AVX dot/norm over padded triplets, scalar libm trig.
br_mode:
 push rbp
 mov rbp,rsp
 sub rsp,64
 mov [rbp-8],rdi
 lea rax,[rdi+rdi*2]
 lea rdx,[rip+br_q]
 lea rax,[rdx+rax*8]
 vmovupd xmm0,[rax]
 vmovsd xmm1,[rax+16]
 vinsertf128 ymm0,ymm0,xmm1,1
 vmulpd ymm1,ymm0,ymm0
 vextractf128 xmm2,ymm1,1
 vhaddpd xmm1,xmm1,xmm1
 vaddsd xmm1,xmm1,xmm2
 vsqrtsd xmm1,xmm1,xmm1
 vaddsd xmm1,xmm1,[rip+br_b]
 vmovsd xmm2,[rip+br_a]
 vdivsd xmm2,xmm2,xmm1
 vbroadcastsd ymm2,xmm2
 vmulpd ymm0,ymm0,ymm2
 vaddpd ymm0,ymm0,[rip+br_offset]
 vmulpd ymm0,ymm0,[rip+br_xyz]
 vextractf128 xmm1,ymm0,1
 vhaddpd xmm0,xmm0,xmm0
 vaddsd xmm0,xmm0,xmm1
 vaddsd xmm0,xmm0,[rdx+rdi*8]
 vmovsd [rbp-16],xmm0
 vmovsd xmm0,[rax+8]
 vzeroupper
 call cos@PLT
 mulsd xmm0,[rip+br_d]
 addsd xmm0,[rip+br_c]
 movsd [rbp-24],xmm0
 cvtsi2sd xmm0,qword ptr [rbp-8]
 mulsd xmm0,[rip+br_f]
 addsd xmm0,[rip+br_e]
 mulsd xmm0,[rip+br_data+32]
 movsd [rbp-32],xmm0
 movsd xmm1,[rbp-16]
 addsd xmm1,xmm0
 movsd [rbp-40],xmm1
 movapd xmm0,xmm1
 call cos@PLT
 mulsd xmm0,[rbp-24]
 addsd xmm0,[rip+br_acc]
 movsd [rip+br_acc],xmm0
 movsd xmm0,[rbp-40]
 call sin@PLT
 mulsd xmm0,[rbp-24]
 addsd xmm0,[rip+br_acc+8]
 movsd [rip+br_acc+8],xmm0
 movsd xmm0,[rbp-16]
 subsd xmm0,[rbp-32]
 movsd [rbp-40],xmm0
 call cos@PLT
 mulsd xmm0,[rbp-24]
 addsd xmm0,[rip+br_acc+16]
 movsd [rip+br_acc+16],xmm0
 movsd xmm0,[rbp-40]
 call sin@PLT
 mulsd xmm0,[rbp-24]
 addsd xmm0,[rip+br_acc+24]
 movsd [rip+br_acc+24],xmm0
 # Reject arithmetic overflow/nonfinite instead of returning NaN.
 lea rdx,[rip+br_acc]
 mov rcx,0x7ff0000000000000
 xor edi,edi
.Lbr_check:
 mov rax,[rdx+rdi*8]
 and rax,rcx
 cmp rax,rcx
 je .Lbr_mode_bad
 inc edi
 cmp edi,4
 jb .Lbr_check
 mov eax,1
 leave
 ret
.Lbr_mode_bad:
 xor eax,eax
 leave
 ret
.section .note.GNU-stack,"",@progbits
