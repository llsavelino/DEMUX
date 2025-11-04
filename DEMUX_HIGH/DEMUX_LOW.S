; ╔═══════════════════════════════════════╗
; ║     Assembly Code - 74HC4067 MUX      ║
; ╚═══════════════════════════════════════╝

; #%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@
#define              __SFR_OFFSET 0x00
; !7!7!7!7!7!7!7@!4!4!4!4@!2!2@!1@@@@@
#include                    "avr/io.h"
; #%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@

; ╔═══════════════════════════════════════╗
; ║        Global Symbols Export          ║
; ╚═══════════════════════════════════════╝

; #%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@
.global    DEMUX_0x01_74HC4067_DEMUX_1
; !7!7!7!7!7!7!7@!4!4!4!4@!2!2@!1@@@@@
.global    DEMUX_0x02_74HC4067_DEMUX_2
; #%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@#%$@

; ╔═══════════════════════════════════════╗
; ║   74HC4067_DEMUX_1 - Inicialização    ║
; ║   Configura pinos e estado inicial    ║
; ╚═══════════════════════════════════════╝

DEMUX_0x01_74HC4067_DEMUX_1:
    ; Configura PC0-PC3 como saídas (S0-S3)
    SBI   DDRC,          0x00
    SBI   DDRC,          0x01
    SBI   DDRC,          0x02
    SBI   DDRC,          0x03
    
    ; Configura PB5 como saída (Enable)
    SBI   DDRB,          0x05

    ; Define estado inicial: todos os bits de seleção em HIGH
    LDI   r17,           0x0F
    OUT   PORTC,         r17
    
    ; Ativa o enable (HIGH)
    SBI   PORTB,         0x05

    RET

; ╔═══════════════════════════════════════╗
; ║   74HC4067_DEMUX_2 - Varredura        ║
; ║   Ciclo contínuo 0→15→0 nos canais    ║
; ╚═══════════════════════════════════════╝

DEMUX_0x02_74HC4067_DEMUX_2:
    ; Configura PORTC inteiro como saída
    LDI   r17,           0xFF
    OUT   DDRC,          r17
    
    ; Configura PB5 como saída (Enable)
    SBI   DDRB,          0x05

; ┌───────────────────────────────────────┐
; │   Loop Principal - Ciclo Infinito     │
; └───────────────────────────────────────┘

AGN:
    ; ═══ Contagem Crescente: 0 → 15 ═══
    LDI   r17,           0x00
    
L1:
    OUT   PORTC,         r17           ; Seleciona canal
    SBI   PORTB,         0x05          ; Mantém enable ativo
    RCALL DELAY_MS                     ; Aguarda
    INC   r17                          ; Próximo canal
    CPI   r17,           0x10          ; Chegou em 16?
    BREQ  EX1                          ; Sim, inverte direção
    RJMP  L1                           ; Não, continua subindo

EX1:
    ; ═══ Contagem Decrescente: 15 → 0 ═══
    DEC   r17                          ; Volta para 15
    DEC   r17                          ; Ajusta para 14 (evita repetir)
    
L2:
    OUT   PORTC,         r17           ; Seleciona canal
    SBI   PORTB,         0x05          ; Mantém enable ativo
    RCALL DELAY_MS                     ; Aguarda
    DEC   r17                          ; Canal anterior
    CPI   r17,           0x00          ; Chegou em 0?
    BREQ  EX2                          ; Sim, reinicia ciclo
    RJMP  L2                           ; Não, continua descendo

EX2:
    RJMP  AGN                          ; Recomeça o ciclo

; ╔═══════════════════════════════════════╗
; ║   DELAY_MS - Rotina de Atraso         ║
; ║   Usa r21, r22, r23 (salvos na stack) ║
; ╚═══════════════════════════════════════╝

DELAY_MS:
    ; Preserva registradores usados
    PUSH  r21
    PUSH  r22
    PUSH  r23

    ; Carrega contadores para delay ~50-100ms
    LDI   r21,           0xFF          ; Contador externo
    
LOOP1:
    LDI   r22,           0xFF          ; Contador médio
    
LOOP2:
    LDI   r23,           0xFF          ; Contador interno
    
LOOP3:
    NOP                                ; 1 ciclo de máquina
    DEC   r23                          ; Decrementa contador interno
    BRNE  LOOP3                        ; Repete até r23 = 0

    DEC   r22                          ; Decrementa contador médio
    BRNE  LOOP2                        ; Repete até r22 = 0

    DEC   r21                          ; Decrementa contador externo
    BRNE  LOOP1                        ; Repete até r21 = 0

    ; Restaura registradores
    POP   r23
    POP   r22
    POP   r21
    
    RET

; ╔═══════════════════════════════════════╗
; ║            End of File                ║
; ╚═══════════════════════════════════════╝