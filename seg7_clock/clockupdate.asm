;
; clockupdate.asm: ECE 266 Lab 3 Starter code, fall 2024
;
; Assembly code for updating the 7-seg to show a running clock.
;
; Created by Zhao Zhang
;

; include C header file
        .cdecls "clockupdate.h"
        .text

; Declaration fields (pointers) to seg7 and ClockUpdate
_seg7           .field  seg7
_ClockUpdate    .field  ClockUpdate

;************************************************************************************
; Task 1: Update the clock
;
; C prototype: void ClockUpdate(uint32_t time)
;
; This is the ClockUpdate callback function in assembly. It replaces the
; same function in your lab2_main.c.
;
; This is the STARTER CODE. At this time it only flashes the colon of the 7-seg.
; Complete the code so that it updates all the four clock digits.
;************************************************************************************
        .global ClockUpdate
        .asmfunc
ClockUpdate     
        PUSH    {LR, r0}        	; push return address and event

        ; check seg7.colon_on and turn it on/off
        LDR     r0, _seg7           ; load the address of seg7 to r0
        LDRB    r1, [r0, #4]        ; r1 = seg7.colon_on
        CMP     r1, #0              ; compare r1 and 0
        BEQ     turn_on_colon       ; if the colon is turned off, jump to the code turning it on
        MOVS    r1, #0              ; now the colon must have been turned on, so turn it off
        STRB    r1, [r0, #4]        ; store 0 to seg7.colon_on
        B       update_seg7_and_return   ; jump to return

turn_on_colon
        MOV     r1, #1              ; r1 = 1
        STRB    r1, [r0, #4]        ; store 1 to seg7.colon_on

        ;**************************************************************
        ; Increment mm:ss counter on 7-seg
        ;**************************************************************

        LDR     r0, _seg7		;loads seg7 register
		LDRB    r1, [r0, #0]	;loads byte
        ;  seconds ones (digit[0])

        ADD     r1, r1, #1		; r1+1
        STRB    r1, [r0, #0]	; store
        CMP     r1, #10			; compare with 10
        BNE     update_seg7_and_return	; check if r1 = 10
        MOVS    r1, #0			; r1 = 0
        STRB    r1, [r0, #0]	;store

        ;seconds tens
        LDRB    r2, [r0, #1]         ; r2 = seg7.digit[1]
        ADD     r2, r2, #1			 ; r2 + 1
        STRB    r2, [r0, #1]		 ; store 1 in r0
        CMP     r2, #6				 ; compare r2 with 6
        BNE     update_seg7_and_return	; if r2 = 6, then reset r2 to 0
        MOVS    r2, #0				 ; r2 = 0
        STRB    r2, [r0, #1]		 ; store value

        ; minutes ones
        LDRB    r3, [r0, #2]         ; r3 = seg7.digit[2]
        ADD     r3, r3, #1
        STRB    r3, [r0, #2]
        CMP     r3, #10
        BNE     update_seg7_and_return
        MOVS    r3, #0
        STRB    r3, [r0, #2]

        ; minutes tens
        LDRB    r4, [r0, #3]         ; r4 = seg7.digit[3]
        ADD     r4, r4, #1
        STRB    r4, [r0, #3]
        CMP     r4, #6
        BNE     update_seg7_and_return
        MOVS    r4, #0
        STRB    r4, [r0, #3]


        ;**************************************************************
        ; YOUR CODE ENDS HERE
        ;**************************************************************

update_seg7_and_return
        ; Physically update the 7-seg
        ;    Call Seg7Update(&seg)
        BL      Seg7Update          ; note that r0 = &seg7 at this time

        ; Schedule a callback after 0.5 seconds:
        ;   Call ScheduleCallback(event, event->time + 500);
        POP     {r0}                ; restore event and time
        LDR     r1, [r0, #8]        ; r1 = event->time
        ADD     r1, #500            ; time += 500
        BL      EventSchedule

        POP     {PC}                ; return
        .end
