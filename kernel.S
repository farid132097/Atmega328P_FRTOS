

 ; File          : kernel.S
 ; Author        : MD. Faridul Islam (faridmdislam@gmail.com)
 ; Description   : AVR kernel for tickless (asynchronous) RTOS
 ; Created       : Jul 27, 2025, 09:30 PM
 ; Last Modified : Nov 29, 2026, 12:50 PM




#include "kernel.h"




;;====================================================== kernel config starting =====================================================;;
.equ                DEF_KERNEL_VER_MAJOR                   ,    0x00                              ;version major                       
.equ                DEF_KERNEL_VER_MINOR                   ,    0x00                              ;version minor                       
.equ                DEF_KERNEL_VER_PATCH                   ,    0x00                              ;version patch                       
.equ                DEF_KER_MAX_THREADS                    ,    0x06                              ;max number of threads               
.equ                DEF_DBG_GPIO_TICK_EN                   ,    0x01                              ;gpio tick debug enable/disable      
.equ                DEF_DBG_GPIO_PORT                      ,    0x00                              ;debug port (0->A, 1->B, 2->C....)   
.equ                DEF_DBG_GPIO_PIN                       ,    0x00                              ;debug pin number                    
.equ                DEF_INFO_BLOCK_SIZE                    ,    0x00                              ;optional info block                 
;;======================================================== kernel config end ========================================================;;






;;================================================== kernel system config starting ==================================================;;
.equ                DEF_KER_STK_SZ                         ,    0x80                              ;stack size for each thread          
.equ                DEF_KER_TCB_SZ                         ,    0x20                              ;TCB size for each thread            
.equ                DEF_KER_TCB_LSFT                       ,    0x05                              ;TCB size = (1 << LSFT)              
.equ                DEF_KER_TMR_DLY                        ,    0x3E8                             ;timer settling delay in ms          
;;===================================================== kernel system config end ====================================================;;






;;=============================================== define hardware reg address starting ==============================================;;
.equ                SRASSR                                 ,    0xB6                              ;manually defined ASSR in SRAM       
.equ                SROCR2B                                ,    0xB4                              ;manually defined OCR2B in SRAM      
.equ                SROCR2A                                ,    0xB3                              ;manually defined OCR2A in SRAM      
.equ                SRTCNT2                                ,    0xB2                              ;manually defined TNCT2 in SRAM      
.equ                SRTCCR2B                               ,    0xB1                              ;manually defined TCCR2B in SRAM     
.equ                SRTCCR2A                               ,    0xB0                              ;manually defined TCCR2A in SRAM     
.equ                SRADCSRA                               ,    0x7A                              ;manually defined ADCSRA in SRAM     
.equ                SRTIMSK2                               ,    0x70                              ;manually defined TIMSK2 in SRAM     
.equ                SRCLKPR                                ,    0x61                              ;manually defined CLKPR in SRAM      
.equ                SRSREG                                 ,    0x5F                              ;manually defined SREG in SRAM       
.equ                SRSPH                                  ,    0x5E                              ;manually defined SPH in SRAM        
.equ                SRSPL                                  ,    0x5D                              ;manually defined SPL in SRAM        
.equ                SRMCUCR                                ,    0x55                              ;manually defined MCUCR in SRAM      
.equ                SRMCUSR                                ,    0x54                              ;manually defined MCUSR in SRAM      
.equ                SRSMCR                                 ,    0x53                              ;manually defined SMCR in SRAM       
.equ                SRACSR                                 ,    0x50                              ;manually defined ACSR in SRAM       
.equ                SRTIFR2                                ,    0x37                              ;manually defined TIFR2 in SRAM      
.equ                IOSREG                                 ,    0x3F                              ;manually defined SREG in IO         
.equ                IOSPH                                  ,    0x3E                              ;manually defined SPH in IO          
.equ                IOSPL                                  ,    0x3D                              ;manually defined SPL in IO          
.equ                IOMCUCR                                ,    0x35                              ;manually defined MCUCR in IO        
.equ                IOMCUSR                                ,    0x34                              ;manually defined MCUSR in IO        
.equ                IOSMCR                                 ,    0x33                              ;manually defined SMCR in IO         
.equ                IOTIFR2                                ,    0x17                              ;manually defined TIFR2 in IO        
;;================================================= define hardware reg address end =================================================;;






;;===================================================== define offsets starting =====================================================;;
.equ                DEF_ST_OFF_MSP                         ,    0x00                              ;msp offset from systmp (L,H)        
.equ                DEF_ST_OFF_ZP                          ,    0x02                              ;zp offset from systmp (L,H)         
.equ                DEF_ST_OFF_IST                         ,    0x04                              ;int state offset from systmp        
.equ                DEF_ST_OFF_RES                         ,    0x05                              ;reserved offset from systmp         
.equ                DEF_SV_OFF_TCNT                        ,    0x00                              ;thread count offset from sysvars    
.equ                DEF_SV_OFF_CTID                        ,    0x01                              ;curr thread id offset from sysvars  
.equ                DEF_SV_OFF_YIELD                       ,    0x02                              ;yield flag offset from sysvars      
.equ                DEF_SV_OFF_TMRSS40                     ,    0x03                              ;40 bit ss timer offset from sysvars 
.equ                DEF_SV_OFF_TMRSS16                     ,    0x08                              ;16 bit ss timer offset from sysvars 
.equ                DEF_SV_OFF_TMRS                        ,    0x0A                              ;32 bit sec timer offset from sysvars
.equ                DEF_SV_OFF_TOTTK                       ,    0x0E                              ;total tick offset from sysvars      
.equ                DEF_SV_OFF_ACTTK                       ,    0x10                              ;active tick offset from sysvars     
.equ                DEF_SV_OFF_USG                         ,    0x12                              ;cpu usage offset from sysvars       
.equ                DEF_SV_OFF_USGAVG                      ,    0x14                              ;avg cpu usage offset from sysvars   
.equ                DEF_SV_OFF_STKRLD                      ,    0x16                              ;systick reload offset from sysvars  
.equ                DEF_SV_OFF_ATOP                        ,    0x18                              ;atomic op flag offset from sysvars  
.equ                DEF_SV_OFF_ATOPTID                     ,    0x19                              ;atomic op tid offset from sysvars   
.equ                DEF_SV_OFF_HLTHOK                      ,    0x1A                              ;health ok flag offset from sysvars  
.equ                DEF_SV_OFF_LST                         ,    0x1B                              ;sleep offset from sysvars           
.equ                DEF_TB_OFF_PRIO                        ,    0x00                              ;thread prio offset from thread ctrl 
.equ                DEF_TB_OFF_STS                         ,    0x01                              ;thread sts offset from thread ctrl  
.equ                DEF_TB_OFF_HLTH                        ,    0x02                              ;health offset from thread ctrl      
.equ                DEF_TB_OFF_HLTHS                       ,    0x03                              ;health set offset from thread ctrl  
.equ                DEF_TB_OFF_PSP                         ,    0x04                              ;psp offset from thread ctrl         
.equ                DEF_TB_OFF_SLP                         ,    0x06                              ;sleep offset from thread ctrl       
.equ                DEF_TB_OFF_TOUT                        ,    0x0A                              ;timeout offset from thread ctrl     
.equ                DEF_TB_OFF_TSTMP                       ,    0x0C                              ;timestamp offset from thread ctrl   
.equ                DEF_TB_OFF_HBCNT                       ,    0x14                              ;heartbeat offset from thread ctrl   
.equ                DEF_TB_OFF_WDT                         ,    0x18                              ;wdt offset from thread ctrl         
;;======================================================== define offsets end =======================================================;;






;;================================================= define global variables starting ================================================;;
.section            .bss                                                                          ;zero-initialised RAM section        
.global             KER_SYS_TMP                                                                   ;export interrupt state temp byte    
KER_SYS_TMP:        .skip 6                                                                       ;saved SREG for int state macros     
.global             KER_SYS_VARS                                                                  ;export system variables block       
KER_SYS_VARS:       .skip 32                                                                      ;sysvars, 32 B reserved (27 used)    
.global             KER_THREAD_CB                                                                 ;export thread blocks array          
KER_THREAD_CB:      .skip DEF_KER_MAX_THREADS * DEF_KER_STK_SZ                                    ;TCB + stack per thread, all threads 
;;=================================================== define global variables end ===================================================;;






;;=================================================== define text section starting ==================================================;;
.section            .text                                                                                                              
;;===================================================== define text section end =====================================================;;






;;================================================= define global functions starting ================================================;;
.global             Kernel_Init                                                                                                        
.global             Kernel_Thread_Create                                                                                               
.global             Kernel_Thread_Sleep                                                                                                
.global             Kernel_Thread_Heartbeat                                                                                            
.global             Kernel_Thread_Health_Set                                                                                           
.global             Kernel_Thread_Health_Get                                                                                           
.global             Kernel_Thread_Health_Check                                                                                         
.global             Kernel_Thread_Run_All                                                                                              
.global             Kernel_Atomic_Start                                                                                                
.global             Kernel_Atomic_End                                                                                                  
.global             Kernel_Tick_SubSeconds_Get                                                                                         
.global             Kernel_Tick_Seconds_Get                                                                                            
.global             Kernel_Timeout_Set                                                                                                 
.global             Kernel_Timeout_Status_Get                                                                                          
.global             Kernel_CPU_Usage_Get                                                                                               
.global             Kernel_Version_Major_Get                                                                                           
.global             Kernel_Version_Minor_Get                                                                                           
.global             Kernel_Version_Patch_Get                                                                                           
;;=================================================== define global functions end ===================================================;;






;;===================================================== debug pin init starting =====================================================;;
.macro              KER_DEBUG_PIN_INIT                                                            ;total 0.5uS @8MHz      (  4 clocks) 
                    #ifdef KER_DBG_ENABLE                                                                                              
                    CBI   KER_DBG_PORT                     ,    KER_DBG_PIN                       ;clear port bit         (  2 clocks) 
                    SBI   KER_DBG_DDR                      ,    KER_DBG_PIN                       ;set bit in DDR         (  2 clocks) 
                    #endif                                                                                                             
.endm                                                                                                                                  
;;======================================================== debug pin init end =======================================================;;






;;====================================================== debug pin set starting =====================================================;;
.macro              KER_DEBUG_PIN_SET                                                             ;total 0.25uS @8MHz     (  2 clocks) 
                    #ifdef KER_DBG_ENABLE                                                                                              
                    SBI   KER_DBG_PORT                     ,    KER_DBG_PIN                       ;set gpio               (  2 clocks) 
                    #endif                                                                                                             
.endm                                                                                                                                  
;;======================================================== debug pin set end ========================================================;;






;;===================================================== debug pin clear starting ====================================================;;
.macro              KER_DEBUG_PIN_CLEAR                                                           ;total 0.25uS @8MHz     (  2 clocks) 
                    #ifdef KER_DBG_ENABLE                                                                                              
                    CBI   KER_DBG_PORT                     ,    KER_DBG_PIN                       ;clear gpio             (  2 clocks) 
                    #endif                                                                                                             
.endm                                                                                                                                  
;;======================================================= debug pin clear end =======================================================;;






;;================================================== interrupt state save starting ==================================================;;
.macro              KER_INTERRUPT_STATE_SAVE                                                      ;total 0.375uS @8MHz    (  3 clocks) 
                    IN    R18                              ,    IOSREG                            ;load val               (  1 clock ) 
                    STS   KER_SYS_TMP                      ,    R18                               ;store val              (  2 clocks) 
.endm                                                                                                                                  
;;===================================================== interrupt state save end ====================================================;;






;;================================================= interrupt state restore starting ================================================;;
.macro              KER_INTERRUPT_STATE_RESTORE                                                   ;total 0.5uS @8MHz      (  4 clocks) 
                    LDS   R18                              ,    KER_SYS_TMP                       ;load interrupt state   (  2 clocks) 
                    SBRC  R18                              ,    0x07                              ;check bit7 (I bit)     (  2 clocks) 
                    SEI                                                                           ;enable interrupt       (  1 clock ) 
.endm                                                                                                                                  
;;=================================================== interrupt state restore end ===================================================;;






;;======================================================= timer init starting =======================================================;;
.macro              KER_TIMER_INIT                                                                ;total 3.50uS @8MHz     ( 28 clocks) 
                    KER_INTERRUPT_STATE_SAVE                                                      ;save interrupt state   (  3 clocks) 
                    CLI                                                                           ;disable interrupts     (  1 clock ) 
                    LDI   R18                              ,    0x00                              ;load val               (  1 clock ) 
                    LDI   R19                              ,    0x03                              ;load val               (  1 clock ) 
                    LDI   R20                              ,    0x07                              ;load val               (  1 clock ) 
                    LDI   R21                              ,    0x20                              ;load val               (  1 clock ) 
                    LDI   R30                              ,    lo8(DEF_KER_TMR_DLY)              ;load val               (  1 clock ) 
                    LDI   R31                              ,    hi8(DEF_KER_TMR_DLY)              ;load val               (  1 clock ) 
                    STS   SRTIMSK2                         ,    R18                               ;clear TIMSK2           (  2 clocks) 
                    STS   SRASSR                           ,    R21                               ;set AS2 bit            (  2 clocks) 
                    STS   SRTCCR2A                         ,    R18                               ;clear TCCR2A           (  2 clocks) 
                    STS   SRTCCR2B                         ,    R19                               ;set prescaler 32       (  2 clocks) 
                KER_TCR2xUB\@:                                                                                                         
                    LDS   R18                              ,    SRASSR                            ;load ASSR              (  2 clocks) 
                    ANDI  R18                              ,    0x03                              ;check TCR2AUB, TCR2BUB (  1 clock ) 
                    BRNE  KER_TCR2xUB\@                                                           ;until bits cleared     (  2 clocks) 
                KER_SETTLING_DLY\@:                                                                                                    
                    LDI   R24                              ,    lo8(1000)                         ;load val               (  1 clock ) 
                    LDI   R25                              ,    hi8(1000)                         ;load val               (  1 clock ) 
                KER_1MS_DLY\@:                                                                                                         
                    NOP                                                                           ;no operation           (  1 clock ) 
                    NOP                                                                           ;no operation           (  1 clock ) 
                    NOP                                                                           ;no operation           (  1 clock ) 
                    NOP                                                                           ;no operation           (  1 clock ) 
                    SBIW  R24                              ,    0x01                              ;decrement us val       (  2 clocks) 
                    BRNE  KER_1MS_DLY\@                                                           ;if not zero, loop      (  2 clocks) 
                    SBIW  R30                              ,    0x01                              ;decrement z pointer    (  2 clocks) 
                    BRNE  KER_SETTLING_DLY\@                                                      ;if not zero, loop      (  2 clocks) 
                    STS   SRTIFR2                          ,    R20                               ;clear bit 0, 1, 2      (  2 clocks) 
                    KER_INTERRUPT_STATE_RESTORE                                                   ;restore interrupt      (  4 clocks) 
.endm                                                                                                                                  
;;========================================================== timer init end =========================================================;;






;;===================================================== timer reload ms starting ====================================================;;
.macro              KER_TIMER_RELOAD_MS                                                           ;total 3.50uS @8MHz     ( 28 clocks) 
                    CPI   R18                              ,    0x01                              ;compare with 1         (  1 clock ) 
                    BRSH  KER_TIMER_RLD_MAX\@                                                     ;skip if >= 1           (1/2 clocks) 
                    LDI   R18                              ,    0x01                              ;clamp to 1             (  1 clock ) 
                KER_TIMER_RLD_MAX\@:                                                                                                   
                    CPI   R18                              ,    0xFB                              ;compare with 251       (  1 clock ) 
                    BRLO  KER_TIMER_RLD_STRT\@                                                    ;skip if < 251          (1/2 clocks) 
                    LDI   R18                              ,    0xFA                              ;clamp to 250           (  1 clock ) 
                KER_TIMER_RLD_STRT\@:                                                             ;start comparing                     
                    CPI   R18                              ,    0x15                              ;compare with 21        (  1 clock ) 
                    BRCS  KER_TIMER_LOAD_TCNT2\@                                                  ;< 21, no correction    (1/2 clocks) 
                    CPI   R18                              ,    0x3F                              ;compare with 63        (  1 clock ) 
                    BRCC  KER_TIMER_RLD_CMP105\@                                                  ;>= 63, check next      (1/2 clocks) 
                    SUBI  R18                              ,    0xFF                              ;add 1                  (  1 clock ) 
                    RJMP  KER_TIMER_LOAD_TCNT2\@                                                  ;go load TCNT2          (  2 clocks) 
                KER_TIMER_RLD_CMP105\@:                                                                                                
                    CPI   R18                              ,    0x69                              ;compare with 105       (  1 clock ) 
                    BRCC  KER_TIMER_RLD_CMP146\@                                                  ;>= 105, check next     (1/2 clocks) 
                    SUBI  R18                              ,    0xFE                              ;add 2                  (  1 clock ) 
                    RJMP  KER_TIMER_LOAD_TCNT2\@                                                  ;go load TCNT2          (  2 clocks) 
                KER_TIMER_RLD_CMP146\@:                                                                                                
                    CPI   R18                              ,    0x92                              ;compare with 146       (  1 clock ) 
                    BRCC  KER_TIMER_RLD_CMP188\@                                                  ;>= 146, check next     (1/2 clocks) 
                    SUBI  R18                              ,    0xFD                              ;add 3                  (  1 clock ) 
                    RJMP  KER_TIMER_LOAD_TCNT2\@                                                  ;go load TCNT2          (  2 clocks) 
                KER_TIMER_RLD_CMP188\@:                                                                                                
                    CPI   R18                              ,    0xBC                              ;compare with 188       (  1 clock ) 
                    BRCC  KER_TIMER_RLD_CMP230\@                                                  ;>= 188, check next     (1/2 clocks) 
                    SUBI  R18                              ,    0xFC                              ;add 4                  (  1 clock ) 
                    RJMP  KER_TIMER_LOAD_TCNT2\@                                                  ;go load TCNT2          (  2 clocks) 
                KER_TIMER_RLD_CMP230\@:                                                                                                
                    CPI   R18                              ,    0xE6                              ;compare with 230       (  1 clock ) 
                    BRCC  KER_TIMER_RLD_ELSE\@                                                    ;>= 230, add 6          (1/2 clocks) 
                    SUBI  R18                              ,    0xFB                              ;add 5                  (  1 clock ) 
                    RJMP  KER_TIMER_LOAD_TCNT2\@                                                  ;go load TCNT2          (  2 clocks) 
                KER_TIMER_RLD_ELSE\@:                                                                                                  
                    SUBI  R18                              ,    0xFA                              ;add 6                  (  1 clock ) 
                KER_TIMER_LOAD_TCNT2\@:                                                                                                
                    NEG   R18                                                                     ;TCNT2 val = 256-ticks  (  1 clock ) 
                    STS   SRTCNT2                          ,    R18                               ;set TCNT2              (  2 clocks) 
.endm                                                                                                                                  
;;======================================================= timer reload ms end =======================================================;;






;;==================================================== timer reload busy starting ===================================================;;
.macro              KER_TIMER_RLD_BUSY                                                            ;total 1.13uS @8MHz     (  9 clocks) 
                KER_TIMER_LOAD_BSY\@:                                                                                                  
                    LDS   R18                              ,    SRASSR                            ;load ASSR              (  2 clocks) 
                    SBRC  R18                              ,    0x04                              ;TCN2UB clear? skip     (1/2 clocks) 
                    RJMP  KER_TIMER_LOAD_BSY\@                                                    ;busy, poll again       (  2 clocks) 
                    LDI   R18                              ,    0x01                              ;TOV2 / TOIE2 bit mask  (  1 clock ) 
                    STS   SRTIFR2                          ,    R18                               ;clear TOV2 flag        (  2 clocks) 
                    STS   SRTIMSK2                         ,    R18                               ;enable ovf interrupt   (  2 clocks) 
.endm                                                                                                                                  
;;====================================================== timer reload busy end ======================================================;;






;;====================================================== context save starting ======================================================;;
.macro              KER_CONTEXT_SAVE                                                              ;total 10.88uS @8MHz    ( 87 clocks) 
                    PUSH  R0                                                                      ;push R0                (  2 clocks) 
                    IN    R0                               ,    IOSREG                            ;save SREG              (  1 clock ) 
                    CLI                                                                           ;clear interrupt        (  1 clock ) 
                    PUSH  R0                                                                      ;save SREG              (  2 clocks) 
                    PUSH  R1                                                                      ;save R1                (  2 clocks) 
                    CLR   R1                                                                      ;clear R1               (  1 clock ) 
                    PUSH  R2                                                                      ;save R2                (  2 clocks) 
                    PUSH  R3                                                                      ;save R3                (  2 clocks) 
                    PUSH  R4                                                                      ;save R4                (  2 clocks) 
                    PUSH  R5                                                                      ;save R5                (  2 clocks) 
                    PUSH  R6                                                                      ;save R6                (  2 clocks) 
                    PUSH  R7                                                                      ;save R7                (  2 clocks) 
                    PUSH  R8                                                                      ;save R8                (  2 clocks) 
                    PUSH  R9                                                                      ;save R9                (  2 clocks) 
                    PUSH  R10                                                                     ;save R10               (  2 clocks) 
                    PUSH  R11                                                                     ;save R11               (  2 clocks) 
                    PUSH  R12                                                                     ;save R12               (  2 clocks) 
                    PUSH  R13                                                                     ;save R13               (  2 clocks) 
                    PUSH  R14                                                                     ;save R14               (  2 clocks) 
                    PUSH  R15                                                                     ;save R15               (  2 clocks) 
                    PUSH  R16                                                                     ;save R16               (  2 clocks) 
                    PUSH  R17                                                                     ;save R17               (  2 clocks) 
                    PUSH  R18                                                                     ;save R18               (  2 clocks) 
                    PUSH  R19                                                                     ;save R19               (  2 clocks) 
                    PUSH  R20                                                                     ;save R20               (  2 clocks) 
                    PUSH  R21                                                                     ;save R21               (  2 clocks) 
                    PUSH  R22                                                                     ;save R22               (  2 clocks) 
                    PUSH  R23                                                                     ;save R23               (  2 clocks) 
                    PUSH  R24                                                                     ;save R24               (  2 clocks) 
                    PUSH  R25                                                                     ;save R25               (  2 clocks) 
                    PUSH  R26                                                                     ;save R26               (  2 clocks) 
                    PUSH  R27                                                                     ;save R27               (  2 clocks) 
                    PUSH  R28                                                                     ;save R28               (  2 clocks) 
                    PUSH  R29                                                                     ;save R29               (  2 clocks) 
                    PUSH  R30                                                                     ;save R30               (  2 clocks) 
                    PUSH  R31                                                                     ;save R31               (  2 clocks) 
                    LDI   R28                              ,    lo8(KER_SYS_VARS)                 ;fetch base pos low     (  1 clock ) 
                    LDI   R29                              ,    hi8(KER_SYS_VARS)                 ;fetch base pos high    (  1 clock ) 
                    LDI   R30                              ,    lo8(KER_THREAD_CB)                ;fetch base pos low     (  1 clock ) 
                    LDI   R31                              ,    hi8(KER_THREAD_CB)                ;fetch base pos high    (  1 clock ) 
                    LDD   R18                              ,    Y + DEF_SV_OFF_CTID               ;fetch curr thread id   (  2 clocks) 
                    LDI   R19                              ,    DEF_KER_STK_SZ                    ;load stack size inc CB (  1 clock ) 
                    MUL   R18                              ,    R19                               ;R1:R0 = tid * blk size (  2 clocks) 
                    ADD   R30                              ,    R0                                ;Z = base + offset (l)  (  1 clock ) 
                    ADC   R31                              ,    R1                                ;Z = base + offset (h)  (  1 clock ) 
                    CLR   R1                                                                      ;restore zero register  (  1 clock ) 
                    IN    R18                              ,    IOSPL                             ;SPL                    (  1 clock ) 
                    IN    R19                              ,    IOSPH                             ;SPH                    (  1 clock ) 
                    STD   Z + DEF_TB_OFF_PSP               ,    R18                               ;store SPL              (  2 clocks) 
                    STD   Z + DEF_TB_OFF_PSP + 1           ,    R19                               ;store SPH              (  2 clocks) 
.endm                                                                                                                                  
;;========================================================= context save end ========================================================;;






;;===================================================== context restore starting ====================================================;;
.macro              KER_CONTEXT_RESTORE                                                           ;total 10.38uS @8MHz    ( 83 clocks) 
                    LDI   R30                              ,    lo8(KER_THREAD_CB)                ;fetch blk base low     (  1 clock ) 
                    LDI   R31                              ,    hi8(KER_THREAD_CB)                ;fetch blk base high    (  1 clock ) 
                    LDD   R18                              ,    Y + DEF_SV_OFF_CTID               ;fetch next thread id   (  2 clocks) 
                    LDI   R19                              ,    DEF_KER_STK_SZ                    ;load thread blk size   (  1 clock ) 
                    MUL   R18                              ,    R19                               ;R1:R0 = tid * blk size (  2 clocks) 
                    ADD   R30                              ,    R0                                ;Z = base + offset (l)  (  1 clock ) 
                    ADC   R31                              ,    R1                                ;Z = base + offset (h)  (  1 clock ) 
                    CLR   R1                                                                      ;restore zero register  (  1 clock ) 
                    LDD   R18                              ,    Z + DEF_TB_OFF_PSP                ;load SPL from TCB      (  2 clocks) 
                    LDD   R19                              ,    Z + DEF_TB_OFF_PSP + 1            ;load SPH from TCB      (  2 clocks) 
                    OUT   IOSPL                            ,    R18                               ;set SPL                (  1 clock ) 
                    OUT   IOSPH                            ,    R19                               ;set SPH                (  1 clock ) 
                    POP   R31                                                                     ;restore R31            (  2 clocks) 
                    POP   R30                                                                     ;restore R30            (  2 clocks) 
                    POP   R29                                                                     ;restore R29            (  2 clocks) 
                    POP   R28                                                                     ;restore R28            (  2 clocks) 
                    POP   R27                                                                     ;restore R27            (  2 clocks) 
                    POP   R26                                                                     ;restore R26            (  2 clocks) 
                    POP   R25                                                                     ;restore R25            (  2 clocks) 
                    POP   R24                                                                     ;restore R24            (  2 clocks) 
                    POP   R23                                                                     ;restore R23            (  2 clocks) 
                    POP   R22                                                                     ;restore R22            (  2 clocks) 
                    POP   R21                                                                     ;restore R21            (  2 clocks) 
                    POP   R20                                                                     ;restore R20            (  2 clocks) 
                    POP   R19                                                                     ;restore R19            (  2 clocks) 
                    POP   R18                                                                     ;restore R18            (  2 clocks) 
                    POP   R17                                                                     ;restore R17            (  2 clocks) 
                    POP   R16                                                                     ;restore R16            (  2 clocks) 
                    POP   R15                                                                     ;restore R15            (  2 clocks) 
                    POP   R14                                                                     ;restore R14            (  2 clocks) 
                    POP   R13                                                                     ;restore R13            (  2 clocks) 
                    POP   R12                                                                     ;restore R12            (  2 clocks) 
                    POP   R11                                                                     ;restore R11            (  2 clocks) 
                    POP   R10                                                                     ;restore R10            (  2 clocks) 
                    POP   R9                                                                      ;restore R9             (  2 clocks) 
                    POP   R8                                                                      ;restore R8             (  2 clocks) 
                    POP   R7                                                                      ;restore R7             (  2 clocks) 
                    POP   R6                                                                      ;restore R6             (  2 clocks) 
                    POP   R5                                                                      ;restore R5             (  2 clocks) 
                    POP   R4                                                                      ;restore R4             (  2 clocks) 
                    POP   R3                                                                      ;restore R3             (  2 clocks) 
                    POP   R2                                                                      ;restore R2             (  2 clocks) 
                    POP   R1                                                                      ;restore R1             (  2 clocks) 
                    POP   R0                                                                      ;pop saved SREG         (  2 clocks) 
                    OUT   IOSREG                           ,    R0                                ;restore SREG           (  1 clock ) 
                    POP   R0                                                                      ;restore R0             (  2 clocks) 
.endm                                                                                                                                  
;;======================================================= context restore end =======================================================;;






;;======================================================= msp zp save starting ======================================================;;
.macro              KER_MSP_ZP_SAVE                                                               ;total 1.25uS @8MHz     ( 10 clocks) 
                    IN    R18                              ,    IOSPL                             ;read SPL               (  1 clock ) 
                    IN    R19                              ,    IOSPH                             ;read SPH               (  1 clock ) 
                    STS   KER_SYS_TMP + DEF_ST_OFF_MSP     ,    R18                               ;store SPL in systmp    (  2 clocks) 
                    STS   KER_SYS_TMP + DEF_ST_OFF_MSP + 1 ,    R19                               ;store SPH in systmp    (  2 clocks) 
                    STS   KER_SYS_TMP + DEF_ST_OFF_ZP      ,    R30                               ;store ZL in systmp     (  2 clocks) 
                    STS   KER_SYS_TMP + DEF_ST_OFF_ZP + 1  ,    R31                               ;store ZH in systmp     (  2 clocks) 
.endm                                                                                                                                  
;;========================================================= msp zp save end =========================================================;;






;;===================================================== msp zp restore starting =====================================================;;
.macro              KER_MSP_ZP_RESTORE                                                            ;total 1.25uS @8MHz     ( 10 clocks) 
                    LDS   R31                              ,    KER_SYS_TMP + DEF_ST_OFF_ZP + 1   ;fetch ZH from systmp   (  2 clocks) 
                    LDS   R30                              ,    KER_SYS_TMP + DEF_ST_OFF_ZP       ;fetch ZL from systmp   (  2 clocks) 
                    LDS   R19                              ,    KER_SYS_TMP + DEF_ST_OFF_MSP + 1  ;fetch SPH from systmp  (  2 clocks) 
                    LDS   R18                              ,    KER_SYS_TMP + DEF_ST_OFF_MSP      ;fetch SPL from systmp  (  2 clocks) 
                    OUT   IOSPL                            ,    R18                               ;set SPL                (  1 clock ) 
                    OUT   IOSPH                            ,    R19                               ;set SPH                (  1 clock ) 
.endm                                                                                                                                  
;;======================================================== msp zp restore end =======================================================;;







.macro              KER_FIND_LST                                               ;total 0.25uS @8MHz     (  2 clocks)                    

.endm                                                                                                                                  






.macro              KER_RUN_SCHEDULER                                                             ;total 15.00uS @8MHz    (120 clocks) 
                    MOVW  R24                              ,    R30                               ;save Z (outgoing TCB)  (  1 clock ) 
                    CLR   R21                                                                     ;lowest prio tid = idle (  1 clock ) 
                    LDI   R23                              ,    0xFF                              ;LST = none             (  1 clock ) 
                    LDD   R26                              ,    Y + DEF_SV_OFF_TCNT               ;fetch thread count     (  2 clocks) 
                    CPI   R26                              ,    0x02                              ;only idle thread?      (  1 clock ) 
                    BRLO  KER_SCH_DONE\@                                                          ;skip loop, idle runs   (1/2 clocks) 
                    LDI   R30                              ,    lo8(KER_THREAD_CB+DEF_KER_STK_SZ) ;Z = thread 1 TCB low   (  1 clock ) 
                    LDI   R31                              ,    hi8(KER_THREAD_CB+DEF_KER_STK_SZ) ;Z = thread 1 TCB high  (  1 clock ) 
                    LDI   R20                              ,    0xFF                              ;lowest prio tmp = idle (  1 clock ) 
                    LDI   R22                              ,    0x01                              ;counter = thread 1     (  1 clock ) 
                KER_SCH_LOOP\@:                                                                                                        
                    LDD   R19                              ,    Z + DEF_TB_OFF_SLP                ;fetch sleep time       (  2 clocks) 
                    TST   R19                                                                     ;sleep zero?            (  1 clock ) 
                    BREQ  KER_SCH_READY\@                                                         ;ready, check prio      (1/2 clocks) 
                    CP    R27                              ,    R19                               ;elapsed vs sleep       (  1 clock ) 
                    BRSH  KER_SCH_WAKE\@                                                          ;elapsed >= sleep, wake (1/2 clocks) 
                    SUB   R19                              ,    R27                               ;sleep -= elapsed       (  1 clock ) 
                    STD   Z + DEF_TB_OFF_SLP               ,    R19                               ;store sleep time       (  2 clocks) 
                    CP    R19                              ,    R23                               ;compare with LST       (  1 clock ) 
                    BRSH  KER_SCH_NEXT\@                                                          ;not lower, skip        (1/2 clocks) 
                    MOV   R23                              ,    R19                               ;update LST             (  1 clock ) 
                    RJMP  KER_SCH_NEXT\@                                                          ;go next thread         (  2 clocks) 
                KER_SCH_WAKE\@:                                                                                                        
                    STD   Z + DEF_TB_OFF_SLP               ,    R1                                ;sleep = 0, ready       (  2 clocks) 
                KER_SCH_READY\@:                                                                                                       
                    LDD   R18                              ,    Z + DEF_TB_OFF_PRIO               ;fetch thread prio      (  2 clocks) 
                    CP    R18                              ,    R20                               ;compare w/ lowest prio (  1 clock ) 
                    BRSH  KER_SCH_NEXT\@                                                          ;not lower, skip        (1/2 clocks) 
                    MOV   R20                              ,    R18                               ;update lowest prio tmp (  1 clock ) 
                    MOV   R21                              ,    R22                               ;update lowest prio tid (  1 clock ) 
                KER_SCH_NEXT\@:                                                                                                        
                    SUBI  R30                              ,    lo8(-DEF_KER_STK_SZ)              ;Z += block size low    (  1 clock ) 
                    SBCI  R31                              ,    hi8(-DEF_KER_STK_SZ)              ;Z += block size high   (  1 clock ) 
                    INC   R22                                                                     ;next thread id         (  1 clock ) 
                    CP    R22                              ,    R26                               ;compare with count     (  1 clock ) 
                    BRLO  KER_SCH_LOOP\@                                                          ;loop until last thread (1/2 clocks) 
                KER_SCH_DONE\@:                                                                                                        
                    STD   Y + DEF_SV_OFF_CTID              ,    R21                               ;store selected tid     (  2 clocks) 
                    STD   Y + DEF_SV_OFF_LST               ,    R23                               ;store LST              (  2 clocks) 
                    MOVW  R30                              ,    R24                               ;restore Z              (  1 clock ) 
.endm                                                                                                                                  






.macro              KER_DISABLE_ANALOG_DOMAIN                                  ;total 0.75uS @8MHz     ( 10 clocks)                    
                #if defined(KER_IDLE_AS_SLEEP)                                                                                         
                    LDS   R18                , SRADCSRA                        ;load ADCSRA            (  2 clocks)                    
                    ANDI  R18                , 0x7F                            ;clear ADEN             (  1 clock )                    
                    STS   SRADCSRA           , R18                             ;set val                (  2 clocks)                    
                    LDS   R18                , SRACSR                          ;load ACSR              (  2 clocks)                    
                    ORI   R18                , 0x80                            ;set ACD                (  1 clock )                    
                    STS   SRACSR             , R18                             ;set val                (  2 clocks)                    
                #endif                                                                                                                 
.endm                                                                                                                                  






.macro              KER_SLEEP_INIT                                             ;total 0.63uS @8MHz     (  5 clocks)                    
                #ifdef KER_IDLE_AS_SLEEP                                                                                               
                    LDI   R18                , 0x06                            ;set SM[2:0] val        (  1 clock )                    
                    STS   SRSMCR             , R18                             ;set sleep control val  (  2 clocks)                    
                #endif                                                                                                                 
.endm                                                                                                                                  






.macro              KER_ENTER_SLEEP                                            ;total 0.75uS @8MHz     (  6 clocks)                    
                #ifdef KER_IDLE_AS_SLEEP                                                                                               
                    LDS   R18                , SRSMCR                          ;load SMCR              (  2 clocks)                    
                    ORI   R18                , 0x01                            ;set SE bit             (  1 clock )                    
                    STS   SRSMCR             , R18                             ;set val                (  2 clocks)                    
                    SLEEP                                                      ;sleep cpu              (  1 clock )                    
                #endif                                                                                                                 
.endm                                                                                                                                  







.macro              KER_EXIT_SLEEP                                             ;total 0.63uS @8MHz     (  5 clocks)                    
                #ifdef KER_IDLE_AS_SLEEP                                                                                               
                    LDS   R18                , SRSMCR                          ;load SMCR              (  2 clocks)                    
                    ANDI  R18                , 0xFE                            ;clear SE bit           (  1 clock )                    
                    STS   SRSMCR             , R18                             ;set val                (  2 clocks)                    
                #endif                                                                                                                 
.endm                                                                                                                                  







.global             __vector_9                                                                                                         
__vector_9:                                                                    ;total 40.00uS @8MHz    (344 clocks)                    
                    KER_DEBUG_PIN_SET                                          ;debug pin set          (  2 clocks)                    
                    KER_CONTEXT_SAVE                                           ;save context           ( 83 clocks)                    

                    LDI   R18                , 0x00                                                                                    
                    STS   SRTIMSK2           , R18                                                                                     

                    KER_RUN_SCHEDULER                                                                                                  
                    KER_LOAD_TASK_ID_AND_SP                                                                                            

                    KER_CONTEXT_RESTORE                                        ;save context           ( 81 clocks)                    
                    KER_DEBUG_PIN_CLEAR                                        ;debug pin clear        (  2 clocks)                    
                    RETI                                                       ;return from interrupt  (  4 clocks)                    






Kernel_Timer_Init:                                                             ;total 11.50uS @8MHz    ( 92 clocks)                    
                    KER_TIMER_INIT                                             ;init timer             (          )                    
                    RET                                                        ;return from subroutine (  4 clocks)                    


Kernel_Vars_Init:                                                              ;total 1.875uS @8MHz    ( 15 clocks)                    
                    LDI   R18                , 0x00                            ;clear for carry prop   (  1 clock )                    
                    STS   KerTID             , R18                             ;store task_id          (  2 clocks)                    
                    STS   KerHPTID           , R18                             ;store hi prio task_id  (  2 clocks)                    
                    STS   KerNTSK            , R18                             ;store ntask            (  2 clocks)                    
                    STS   KerLST             , R18                             ;store lowest sleep dur (  2 clocks)                    
                    STS   KerSCHM            , R18                             ;store scheduler mode   (  2 clocks)                    
                    RET                                                        ;return from subroutine (  4 clocks)                    



Kernel_Task_Create:                                                            ;total 21.50uS @8MHz    (172 clocks)                    
                    KER_MSP_ZP_SAVE                                            ;push MSP and ZP        ( 18 clocks)                    
                    ;set priority to KerPrio+task_id                                                                                   
                    LDI   R30                , lo8(KerPrio)                    ;load low byte          (  1 clock )                    
                    LDI   R31                , hi8(KerPrio)                    ;load high byte         (  1 clock )                    
                    LDS   R18                , KerTID                          ;fetch task_id          (  2 clocks)                    
                    ADD   R30                , R18                             ;add offset to array    (  1 clock )                    
                    LDI   R18                , 0x00                            ;clear for carry prop   (  1 clock )                    
                    ADC   R31                , R18                             ;add carry if any       (  1 clock )                    
                    ST    Z                  , R22                             ;save priority          (  2 clocks)                    

                    ;set task status to KerSleep+task_id                                                                               
                    LDI   R30                , lo8(KerSleep)                   ;load low byte          (  1 clock )                    
                    LDI   R31                , hi8(KerSleep)                   ;load high byte         (  1 clock )                    
                    LDS   R18                , KerTID                          ;fetch task_id          (  2 clocks)                    
                    ADD   R30                , R18                             ;add offset to array    (  1 clock )                    
                    LDI   R18                , 0x00                            ;clear for carry prop   (  1 clock )                    
                    ADC   R31                , R18                             ;add carry if any       (  1 clock )                    
                    ST    Z                  , R22                             ;save priority          (  2 clocks)                    
                    LDI   R18                , 0x00                            ;set sleep time->ready  (  1 clock )                    
                    ST    Z                  , R18                             ;save status            (  2 clocks)                    

                    ;stack pointer for current task (KerStack + KER_STK_SZ*(task_id+1) - 1) ->stack top                                
                    LDS   R18                , KerTID                          ;load task_id           (  2 clocks)                    
                    INC   R18                                                  ;increment task_id      (  1 clock )                    
                    LDI   R19                , KER_STK_SZ                      ;load stack size        (  1 clock )                    
                    MUL   R18                , R19                             ;multiply to get offset (  2 clocks)                    
                    MOV   R30                , R0                              ;load multiplied low    (  1 clocks)                    
                    MOV   R31                , R1                              ;load multiplied high   (  1 clocks)                    
                    SBIW  R30                , 0x01                            ;dec multiplied val-1   (  2 clocks)                    
                    CLR   R1                                                   ;gcc expects cleared    (  1 clock )                    
                    LDI   R18                , lo8(KerStack)                   ;load base addr low     (  1 clock )                    
                    LDI   R19                , hi8(KerStack)                   ;load base addr high    (  1 clock )                    
                    ADD   R30                , R18                             ;add low bytes          (  1 clock )                    
                    ADC   R31                , R19                             ;add high bytes+carry   (  1 clock )                    
                    OUT   IOSPL              , R30                             ;load SPL               (  1 clock )                    
                    OUT   IOSPH              , R31                             ;load SPH               (  1 clock )                    
                    ;function argument directly returns word address                                                                   
                    PUSH  R24                                                  ;push word addr low     (  2 clocks)                    
                    PUSH  R25                                                  ;push word addr high    (  2 clocks)                    
                    ;push context to stack of this task                                                                                
                    SEI                                                        ;enable interrupt       (  1 clock )                    
                    KER_CONTEXT_SAVE                                           ;save context           ( 68 clocks)                    
                    ;read stack pointer of current task (necessary when restore)                                                       
                    IN    R18                , IOSPL                           ;read SPL               (  1 clock )                    
                    IN    R19                , IOSPH                           ;read SPH               (  1 clock )                    
                    ;calculate the address where current task's SP will be stored and store SP                                         
                    LDS   R20                , KerTID                          ;load task_id           (  2 clocks)                    
                    LSL   R20                                                  ;left shift to multiply (  1 clock )                    
                    LDI   R30                , lo8(KerTSP)                     ;fetch base pos low     (  1 clock )                    
                    LDI   R31                , hi8(KerTSP)                     ;fetch base pos high    (  1 clock )                    
                    ADD   R30                , R20                             ;add offset to array    (  1 clock )                    
                    LDI   R20                , 0x00                            ;clear reg              (  1 clock )                    
                    ADC   R31                , R20                             ;add carry if any       (  1 clock )                    
                    ST    Z+                 , R18                             ;SPL at KerTSP+offset   (  2 clocks)                    
                    ST    Z                  , R19                             ;SPH at KerTSP+offset   (  2 clocks)                    
                    ;increment task_id                                                                                                 
                    LDS   R18                , KerTID                          ;load task_id           (  2 clocks)                    
                    INC   R18                                                  ;increment task_id      (  1 clock )                    
                    STS   KerTID             , R18                             ;store task_id          (  2 clocks)                    
                    ;increment ntask                                                                                                   
                    LDS   R18                , KerNTSK                         ;load ntask             (  2 clocks)                    
                    INC   R18                                                  ;increment ntask        (  1 clock )                    
                    STS   KerNTSK            , R18                             ;store ntask            (  2 clocks)                    
                    KER_MSP_ZP_RESTORE                                         ;pop MSP and ZP         ( 18 clocks)                    
                    RET                                                        ;return from subroutine (  4 clocks)                    





Kernel_Task_Idle:                                                                                                                      
                    KER_SLEEP_INIT                                             ;sleep init             (  5 clocks)                    
                IDLE_LOOP:                                                     ;forever loop                                           
                    ;KER_DISABLE_ANALOG_DOMAIN                         ;disable adc, ac        ( 10 clocks)                            
                    LDI   R24                , 100                                                                                     
                    CALL  Kernel_Task_Sleep                                                                                            
                    JMP   IDLE_LOOP                                            ;jump to loop start     (  2 clocks)                    





Kernel_Init:                                                                   ;total 39.75uS @8MHz    (318 clocks)                    
                    CLI                                                        ;clear interrupt        (  1 clock )                    
                    KER_MSP_ZP_SAVE                                            ;push MSP and ZP        ( 18 clocks)                    
                    KER_DEBUG_PIN_INIT                                         ;debug pin init         (  4 clocks)                    
                    CALL  Kernel_Vars_Init                                     ;variables init         ( 15 clocks)                    

                    KER_MSP_ZP_RESTORE                                         ;pop MSP and ZP         ( 18 clocks)                    
                    LDI   R24                , lo8(Kernel_Task_Idle)           ;load func addr low     (  1 clock )                    
                    LDI   R25                , hi8(Kernel_Task_Idle)           ;load func addr high    (  1 clock )                    
                    LSR   R25                                                  ;right shift to divide  (  1 clock )                    
                    ROR   R24                                                  ;rotate right th carry  (  1 clock )                    
                    LDI   R22                , 0xFF                            ;set max val            (  1 clock )                    
                    CALL  Kernel_Task_Create                                                                                           
                    RET                                                        ;return from subroutine (  4 clocks)                    






Kernel_Start_Tasks:                                                            ;total 25.63uS @8MHz    (205 clocks)                    
                    LDI   R18                , 0x00                            ;clear for carry prop   (  1 clock )                    
                    STS   KerTID             , R18                             ;store task_id          (  2 clocks)                    
                    KER_LOAD_TASK_ID_AND_SP                                    ;load next task id, SP  ( 14 clocks)                    
                    KER_CONTEXT_RESTORE                                        ;restore context        ( 68 clocks)                    
                    CALL  Kernel_Timer_Init                                    ;timer init             (--- clocks)                    
                    SEI                                                                                                                
                    RET                                                        ;return from subroutine (  4 clocks)                    





Kernel_Task_Sleep:                                                             ;total 37.25uS @8MHz    (298 clocks)                    
                    STS   KerLST             , R24                             ;store val              (  2 clocks)                    
                    KER_TIMER_RELOAD_MS                                        ;reload val             (--- clocks)                    
                    KER_ENTER_SLEEP                                                                                                    
                    RET                                                        ;return from subroutine (  4 clocks)                    



Kernel_Task_Sleep_Test:                                                        ;total 37.25uS @8MHz    (298 clocks)                    
                    LDI   R30                , lo8(KerSleep)                   ;fetch base pos low     (  1 clock )                    
                    LDI   R31                , hi8(KerSleep)                   ;fetch base pos high    (  1 clock )                    
                    LDS   R18                , KerTID                          ;load TID               (  1 clock )                    
                    ADD   R30                , R18                             ;add regs               (  1 clock )                    
                    LDI   R18                , 0x00                            ;clear reg              (  1 clock )                    
                    ADC   R31                , R18                             ;add regs with carry    (  1 clock )                    
                    ST    Z                  , R24                             ;store val              (  2 clocks)                    
                    RET                                                        ;return from subroutine (  4 clocks)                    