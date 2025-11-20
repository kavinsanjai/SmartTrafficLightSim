    .MODEL SMALL
    .STACK 100h

BOX STRUC
    x1     DW ?     
    x2     DW ?     
    y1     DW ?     ; top y coordinate
    y2     DW ?     ; bottom y coordinate
    color  DB ?     ; box (car or square) color
BOX ENDS


    DOWN_GAP1 EQU 10    ; Gap for downward car 2
    DOWN_GAP2 EQU 20    ; Gap for downward car 3

    UP_GAP1   EQU 10    ; Gap for upward car 2
    UP_GAP2   EQU 20    ; Gap for upward car 3

    .DATA
        line       DW 0
        bg_color   DB 15         ; Background color (white)
        
        cars       BOX 3 DUP (<0,5,85,95,4>)
        CAR_SIZE   EQU 9

        Square1  dw 85,90,132,140,2      ; Green square  (Square 1)
        Square2  dw 95,100,132,140,14     ; Yellow square (Square 2)
        Square3  dw 105,110,132,140,4     ; Red square    (Square 3)

        Square4  dw 104,111,40,45,2      ; Square 4
        Square5  dw 104,111,50,55,14     ; Square 5
        Square6  dw 104,111,60,65,4      ; Square 6

        Square7  dw 185,190,60,67,4      ; Square 7
        Square8  dw 195,200,60,67,14     ; Square 8
        Square9  dw 205,210,60,67,2      ; Square 9

        Square10 dw 190,197,130,135,4     ; Square 10
        Square11 dw 190,197,140,145,14    ; Square 11
        Square12 dw 190,197,150,155,2     ; Square 12

        delay1  DW 1d      ; Delay value for Situation 0 (10 sec approx)
        delay2  DW 1000d   ; Delay value for Situation 1
        delay3  DW 2000d   ; Delay value for Situation 2
        delay4  DW 3000d   ; Delay value for Situation 3
       

        car1 dw  5,10,85,95,4
        car2 dw  15,20,85,95,4
        car3 dw  25,30,85,95,4
    
        LeftCar1 DW 310,315,110,120,7
        LeftCar2 DW 330,335,110,120,7
        LeftCar3 DW 350,355,110,120,7

        verticalCar1 DW 157,167,10,15,2
        verticalCar2 DW 157,167,20,25,2
        verticalCar3 DW 157,167,30,35,2

        upCar1 DW 130,140,180,185,5
        upCar2 DW 130,140,170,175,5
        upCar3 DW 130,140,160,165,5

        var1 dw 0
        var2 dw 0
        var3 dw 0
        var4 dw 0

        count1  DW 0      
        count2  DW 0      
        count3  DW 0
        count4  DW 0

        
    .CODE
    MAIN PROC
        MOV AX, @DATA
        MOV DS, AX
        MOV AH, 0
        MOV AL, 13h
        INT 10h

        CALL FILL_SCREEN
        CALL DRAW_SOLID_VERTICAL
        CALL DRAW_SOLID_HORIZONTAL
        MOV BX, 150
        CALL DRAW_DASHED_VERTICAL
        CALL DRAW_DASHED_HORIZONTAL
        CALL DRAW_RECTANGLE
        CALL DRAW_RECTANGLE2
        CALL DRAW_RECTANGLE3
        CALL DRAW_RECTANGLE4

        CALL DRAW_INITIAL_SQUARES

        MOV WORD PTR cars+(TYPE BOX), 30      ; second car x1
        MOV WORD PTR cars+(TYPE BOX)+2, 35      ; second car x2
        MOV BYTE PTR cars+(TYPE BOX)+8, 4       ; second car color
        MOV WORD PTR cars+2*(TYPE BOX), 60      ; third car x1
        MOV WORD PTR cars+2*(TYPE BOX)+2, 65      ; third car x2
        MOV BYTE PTR cars+2*(TYPE BOX)+8, 4  
        
    WaitKey:
        MOV AH, 01h
        INT 16h
        CMP AL, 'm'
        JNE WaitKey

        MoveLoop:
            DEC delay1
            DEC delay2
            DEC delay3
            DEC delay4
            CMP var1,1
            JNE .SkipLR
            CALL move_right_cars
        .SkipLR:
            CMP var2, 1
            JNE .SkipVM
            CALL vertical_moving
        .SkipVM:
            CMP var3, 1
            JNE .SkipLF
            CALL left_formation
        .SkipLF:
            CMP var4, 1
            JNE .SkipUM
            CALL upward_moving
        .SkipUM:
            CMP delay1,0 
            JNE .Chk2
            CALL SITUATION0
            MOV var1, 1
            MOV var2, 0
            MOV var3, 0
            MOV var4, 0
            MOV delay1, 4000d
        .Chk2:
            CMP delay2, 0
            JNE .Chk3
            CALL SITUATION1
            MOV var1, 0
            MOV var2, 1
            MOV var3, 0
            MOV var4, 0
            MOV delay2, 4000d
        .Chk3:
            CMP delay3, 0
            JNE .Chk4
            CALL SITUATION2
            MOV var1, 0
            MOV var2, 0
            MOV var3, 1
            MOV var4, 0
            MOV delay3, 4000d
        .Chk4:
            CMP delay4, 0d
            JNE .DoDelay
            CALL SITUATION3
            MOV var1, 0
            MOV var2, 0
            MOV var3, 0
            MOV var4, 1
            MOV delay4, 4000d
            call adjust_delays 

        .DoDelay:
            CALL DELAY
            JMP MoveLoop
        MAIN ENDP
ADJUST_DELAYS PROC
    ; — find max of count1–count4, result index in SI, max value in AX —
    MOV     AX, [count1]
    MOV     SI, 1

    CMP     [count2], AX
    JLE     .chks3
    MOV     AX, [count2]
    MOV     SI, 2
.chks3:
    CMP     [count3], AX
    JLE     .chks4
    MOV     AX, [count3]
    MOV     SI, 3
.chks4:
    CMP     [count4], AX
    JLE     .set_base
    MOV     AX, [count4]
    MOV     SI, 4

.set_base:
    ; — add +1000 to every delay —
    MOV     BX, [delay1]
    ADD     BX, 1000d
    MOV     [delay1], BX

    MOV     BX, [delay2]
    ADD     BX, 1000d
    MOV     [delay2], BX

    MOV     BX, [delay3]
    ADD     BX, 1000d
    MOV     [delay3], BX

    MOV     BX, [delay4]
    ADD     BX, 1000d
    MOV     [delay4], BX

    ; — now give the “next” lanes +1000 based on SI —
    CMP     SI, 1
    JE      .add_after1
    CMP     SI, 2
    JE      .add_after2
    CMP     SI, 3
    JE      .add_after3
    ; if SI == 4, no further lanes to adjust
    JMP     .done

.add_after1:
    ; highest was lane1 ? add to lanes 2, 3, 4
    ADD     [delay2], 1000d
    ADD     [delay3], 1000d
    ADD     [delay4], 1000d
    JMP     .done

.add_after2:
    ; highest was lane2 ? add to lanes 3, 4
    ADD     [delay3], 1000d
    ADD     [delay4], 1000d
    JMP     .done

.add_after3:
    ; highest was lane3 ? add to lane 4 only
    ADD     [delay4], 1000d

.done:
    RET
ADJUST_DELAYS ENDP



move_right_cars PROC

    ;----------------------------------------------------------------------
    ; 1) Handle the three "upCar" objects based on their current y1 position
    ;----------------------------------------------------------------------
    lea     si, upCar1
    mov     ax, [si+4]           ; AX = upCar1.y1

    cmp     ax, 75
    jl      SKIP_UPCARS1          ; y1 < 75 or above allowed bands
    cmp     ax, 120
    jge     SKIP_UPCARS1         ; y1 >= 120 => skip reposition

    cmp     ax, 100
    jl      SET_UPCARS_LOW       ; 75 <= y1 < 100
    jmp     SET_UPCARS_HIGH      ; 100 <= y1 < 120

SET_UPCARS_HIGH:
    ; Erase old boxes
    lea     si, upCar1
    call    FLUSH_BOX
    lea     si, upCar2
    call    FLUSH_BOX
    lea     si, upCar3
    call    FLUSH_BOX

    ; Place in high band
    mov     word ptr [upCar1+4], 120
    mov     word ptr [upCar1+6], 125
    mov     word ptr [upCar2+4], 140
    mov     word ptr [upCar2+6], 145
    mov     word ptr [upCar3+4], 160
    mov     word ptr [upCar3+6], 165

    ; Redraw
    lea     si, upCar1
    call    DRAW_BOX
    lea     si, upCar2
    call    DRAW_BOX
    lea     si, upCar3
    call    DRAW_BOX
    jmp     PROCESS_CARS
skip_upcars1:
        jmp skip_upCars

SET_UPCARS_LOW:
    ; Erase old boxes
    lea     si, upCar1
    call    FLUSH_BOX
    lea     si, upCar2
    call    FLUSH_BOX
    lea     si, upCar3
    call    FLUSH_BOX

    ; Place in low band
    mov     word ptr [upCar1+4], 55
    mov     word ptr [upCar1+6], 60
    mov     word ptr [upCar2+4], 70
    mov     word ptr [upCar2+6], 75
    mov     word ptr [upCar3+4], 85
    mov     word ptr [upCar3+6], 90

    ; Redraw
    lea     si, upCar1
    call    DRAW_BOX
    lea     si, upCar2
    call    DRAW_BOX
    lea     si, upCar3
    call    DRAW_BOX
    jmp     PROCESS_CARS

SKIP_UPCARS:

PROCESS_CARS:
    ;----------------------------------------------------------------------
    ; 2) Erase and move the three main cars horizontally (car1, car2, car3)
    ;----------------------------------------------------------------------
    lea     si, car1
    call    FLUSH_BOX
    lea     si, car2
    call    FLUSH_BOX
    lea     si, car3
    call    FLUSH_BOX

    lea     si, car1
    inc     word ptr [si]        ; x1++
    inc     word ptr [si+2]      ; x2++

    cmp     word ptr [si], 640
    jl      UPDATE_FOLLOWERS     ; normal path if not past edge

    
    mov     word ptr [car1],    0
    mov     word ptr [car1+2],  5
    mov     word ptr [car2],   20
    mov     word ptr [car2+2], 25
    mov     word ptr [car3],   40
    mov     word ptr [car3+2], 45
    jmp     DRAW_AND_COUNT

UPDATE_FOLLOWERS:
    ; Set car2/car3 positions relative to car1
    mov     ax, [car1]
    add     ax, 17
    mov     word ptr car2, ax
    mov     ax, [car1+2]
    add     ax, 17
    mov     word ptr car2+2, ax
    mov     ax, [car2]
    add     ax, 17
    mov     word ptr car3, ax
    mov     ax, [car2+2]
    add     ax, 17
    mov     word ptr car3+2, ax

DRAW_AND_COUNT:
    lea     si, car1
    call    DRAW_BOX
    lea     si, car2
    call    DRAW_BOX
    lea     si, car3
    call    DRAW_BOX

    lea     si, car1
    mov     ax, [si+2]           ; AX = car1.y2
    cmp     ax, 140
    jl      END_MOVE
    mov     ax, count1
    add     ax, 3
    mov     count1, ax

END_MOVE:
    ret

move_right_cars ENDP
left_formation PROC
    lea   si, verticalCar1
    mov   ax, [si+4]        ; AX = verticalCar1.y1

    cmp   ax, 75
    jl    RESP5             ; below band
    cmp   ax, 125
    jge   RESP5             ; above band

    cmp   ax, 100
    jl    RANGE_LOW1        ; 100 = y1 < 125
    jmp   RANGE_HIGH1       ; 125 = y1 < 155

RANGE_HIGH1:
    lea   si, verticalCar1
    call  FLUSH_BOX
    lea   si, verticalCar2
    call  FLUSH_BOX
    lea   si, verticalCar3
    call  FLUSH_BOX

    mov   word ptr [verticalCar1+4], 155
    mov   word ptr [verticalCar1+6], 160
    mov   word ptr [verticalCar2+4], 140
    mov   word ptr [verticalCar2+6], 145
    mov   word ptr [verticalCar3+4], 126
    mov   word ptr [verticalCar3+6], 130

    lea   si, verticalCar1
    call  DRAW_BOX
    lea   si, verticalCar2
    call  DRAW_BOX
    lea   si, verticalCar3
    call  DRAW_BOX

    jmp   RESP6

RESP5:
    jmp   RESP6

RANGE_LOW1:
    lea   si, verticalCar1
    call  FLUSH_BOX
    lea   si, verticalCar2
    call  FLUSH_BOX
    lea   si, verticalCar3
    call  FLUSH_BOX

    mov   word ptr [verticalCar1+4],  40
    mov   word ptr [verticalCar1+6],  45
    mov   word ptr [verticalCar2+4],  55
    mov   word ptr [verticalCar2+6],  60
    mov   word ptr [verticalCar3+4],  70
    mov   word ptr [verticalCar3+6],  74

    lea   si, verticalCar1
    call  DRAW_BOX
    lea   si, verticalCar2
    call  DRAW_BOX
    lea   si, verticalCar3
    call  DRAW_BOX

    jmp   RESP6

RESP6:
    ; --- horizontal “left car” movement & reset logic ---
    lea   si, LeftCar1
    call  FLUSH_BOX
    lea   si, LeftCar2
    call  FLUSH_BOX
    lea   si, LeftCar3
    call  FLUSH_BOX

    lea   si, LeftCar1
    dec   word ptr [si]       ; x1--
    dec   word ptr [si+2]     ; x2--
    cmp   word ptr [si], 0
    jl    ResetLeft           ; reset if off-screen

    ; leader still visible—reposition followers
    mov   ax, [LeftCar1]      ; leader.x1
    add   ax, 20
    mov   word ptr [LeftCar2],    ax
    mov   ax, [LeftCar1+2]    ; leader.x2
    add   ax, 20
    mov   word ptr [LeftCar2+2],  ax

    mov   ax, [LeftCar2]      ; follower2.x1
    add   ax, 20
    mov   word ptr [LeftCar3],     ax
    mov   ax, [LeftCar2+2]    ; follower2.x2
    add   ax, 20
    mov   word ptr [LeftCar3+2],   ax

    jmp   AfterReset          ; skip the reset block

ResetLeft:
    ; reset all three cars to starting positions
    mov   word ptr [LeftCar1],   310
    mov   word ptr [LeftCar1+2], 315
    mov   word ptr [LeftCar2],   330
    mov   word ptr [LeftCar2+2], 335
    mov   word ptr [LeftCar3],   350
    mov   word ptr [LeftCar3+2], 355

AfterReset:
    ; draw cars at final positions
    lea   si, LeftCar1
    call  DRAW_BOX
    lea   si, LeftCar2
    call  DRAW_BOX
    lea   si, LeftCar3
    call  DRAW_BOX

    ; ?— Only run this block if verticalCar1.y2 = 140
    lea   si, LeftCar1
    mov   ax, [si+2]                        ; AX = car1.y2
    cmp   ax, 140              
    jl    END_MOVE2                      ; skip increment if still below 140
    mov   ax, count3
    add   ax, 5
    mov   count3, ax

END_MOVE2:
    ret
left_formation ENDP




vertical_moving PROC

    lea     si, car1
    mov     ax, [si+2]           ; AX = car1.x2

    cmp     ax, 90
    jl      DO_RESPAWN1          ; too far left
    cmp     ax, 180
    jge     DO_RESPAWN1          ; too far right

    cmp     ax, 140
    jle     RANGE1               ;  90 = x2 < 142
    jmp     RANGE2               ; 142 < x2 < 180

RANGE1:
    lea     si, car1  
     call FLUSH_BOX
    lea     si, car2  
     call FLUSH_BOX
    lea     si, car3  
     call FLUSH_BOX

    mov     word ptr [car1],   110
    mov     word ptr [car1+2], 115
    mov     word ptr [car2],    95
    mov     word ptr [car2+2], 100
    mov     word ptr [car3],    80
    mov     word ptr [car3+2],  85

    lea     si, car1  
     call DRAW_BOX
    lea     si, car2  
     call DRAW_BOX
    lea     si, car3  
     call DRAW_BOX
    jmp     DO_RESPAWN

DO_RESPAWN1:
    jmp     DO_RESPAWN

RANGE2:
    lea     si, car1  
     call FLUSH_BOX
    lea     si, car2  
     call FLUSH_BOX
    lea     si, car3  
     call FLUSH_BOX

    mov     word ptr [car1],   210
    mov     word ptr [car1+2], 215
    mov     word ptr [car2],   195
    mov     word ptr [car2+2], 200
    mov     word ptr [car3],   180
    mov     word ptr [car3+2], 185

    lea     si, car1  
     call DRAW_BOX
    lea     si, car2  
     call DRAW_BOX
    lea     si, car3  
     call DRAW_BOX
    jmp     DO_RESPAWN

DO_RESPAWN:

    lea     si, verticalCar1  
     call FLUSH_BOX
    lea     si, verticalCar2  
     call FLUSH_BOX
    lea     si, verticalCar3  
     call FLUSH_BOX

    ; Advance leader by 1 pixel
    lea     si, verticalCar1
    add     word ptr [si+4], 1    ; y1++
    add     word ptr [si+6], 1    ; y2++

    ; If leader passed bottom (y2 = 200), wrap to top
    cmp     word ptr [si+6], 200
    jl      VLeaderOk
    mov     word ptr [si+4], 10
    mov     word ptr [si+6], 15
VLeaderOk:

    ; Copy leader’s X coords to follower1 & follower2
    mov     ax, [verticalCar1]
    mov     word ptr [verticalCar2], ax
    mov     word ptr [verticalCar3], ax
    mov     ax, [verticalCar1+2]
    mov     word ptr [verticalCar2+2], ax
    mov     word ptr [verticalCar3+2], ax

    ; Stack the two followers below the leader
    mov     ax, [verticalCar1+4]
    add     ax, DOWN_GAP1
    mov     word ptr [verticalCar2+4], ax
    mov     ax, [verticalCar1+6]
    add     ax, DOWN_GAP1
    mov     word ptr [verticalCar2+6], ax

    mov     ax, [verticalCar1+4]
    add     ax, DOWN_GAP2
    mov     word ptr [verticalCar3+4], ax
    mov     ax, [verticalCar1+6]
    add     ax, DOWN_GAP2
    mov     word ptr [verticalCar3+6], ax

   
    lea     si, verticalCar1  
     call DRAW_BOX
    lea     si, verticalCar2  
     call DRAW_BOX
    lea     si, verticalCar3  
     call DRAW_BOX

    ;---------------------------------------------------------------------- 
    ; 3) Only now check if leader’s y2 = 100 and bump the counter
    ;---------------------------------------------------------------------- 
    lea     si, verticalCar1
    mov     ax, [si+6]           ; AX = verticalCar1.y2
    cmp     ax, 100
    jl      END_MOVE1
    mov     ax, count2
    add     ax, 3
    mov     count2, ax

END_MOVE1:
    ret
vertical_moving ENDP


upward_moving PROC
    lea     si, leftcar1
    mov     ax, [si+2]        ; AX = car1.x2

    cmp     ax, 90
    jl      DO_RESPAWNleft1   ; too far left
    cmp     ax, 190
    jge     DO_RESPAWNleft1   ; too far right

    cmp     ax, 140
    jle     RANGE1_2          ; 90 = x2 = 140
    jmp     RANGE2_2          ; 140 < x2 < 190

RANGE1_2:
    lea     si, leftcar1
    call    FLUSH_BOX
    lea     si, leftcar2
    call    FLUSH_BOX
    lea     si, leftcar3
    call    FLUSH_BOX

    mov     word ptr [leftcar1],   110
    mov     word ptr [leftcar1+2], 115
    mov     word ptr [leftcar2],    95
    mov     word ptr [leftcar2+2], 100
    mov     word ptr [leftcar3],    80
    mov     word ptr [leftcar3+2],  85

    lea     si, leftcar1
    call    DRAW_BOX
    lea     si, leftcar2
    call    DRAW_BOX
    lea     si, leftcar3
    call    DRAW_BOX
    jmp     DO_RESPAWNleft

DO_RESPAWNleft1:
    jmp     DO_RESPAWNleft

RANGE2_2:
    lea     si, leftcar1
    call    FLUSH_BOX
    lea     si, leftcar2
    call    FLUSH_BOX
    lea     si, leftcar3
    call    FLUSH_BOX

    mov     word ptr [leftcar1],   180
    mov     word ptr [leftcar1+2], 185
    mov     word ptr [leftcar2],   195
    mov     word ptr [leftcar2+2], 200
    mov     word ptr [leftcar3],   210
    mov     word ptr [leftcar3+2], 215

    lea     si, leftcar1
    call    DRAW_BOX
    lea     si, leftcar2
    call    DRAW_BOX
    lea     si, leftcar3
    call    DRAW_BOX
    jmp     DO_RESPAWNleft

DO_RESPAWNleft:
    ; flush the upward-moving cars
    lea     si, upCar1
    call    FLUSH_BOX
    lea     si, upCar2
    call    FLUSH_BOX
    lea     si, upCar3
    call    FLUSH_BOX

    ; ALWAYS move the leader up by 1
    lea     si, upCar1
    sub     word ptr [si+4], 1    ; y1--
    sub     word ptr [si+6], 1    ; y2--
    cmp     word ptr [si+4], 0
    jge     UpLeaderOk2
    mov     word ptr [si+4], 180  ; wrap-around
    mov     word ptr [si+6], 185
UpLeaderOk2:
    ; reposition followers
    mov     ax, [upCar1]
    mov     word ptr [upCar2], ax
    mov     word ptr [upCar3], ax
    mov     ax, [upCar1+2]
    mov     word ptr [upCar2+2], ax
    mov     word ptr [upCar3+2], ax

    mov     ax, [upCar1+4]
    sub     ax, UP_GAP1
    mov     word ptr [upCar2+4], ax
    mov     ax, [upCar1+6]
    sub     ax, UP_GAP1
    mov     word ptr [upCar2+6], ax

    mov     ax, [upCar1+4]
    sub     ax, UP_GAP2
    mov     word ptr [upCar3+4], ax
    mov     ax, [upCar1+6]
    sub     ax, UP_GAP2
    mov     word ptr [upCar3+6], ax

DRAW_AND_COUNT4:
    ; draw them
    lea     si, upCar1
    call    DRAW_BOX
    lea     si, upCar2
    call    DRAW_BOX
    lea     si, upCar3
    call    DRAW_BOX

    ; only increment count4 when leader’s y2 < 100
    lea     si, upCar1
    mov     ax, [si+6]        ; y2
    cmp     ax, 100
    jl      COUNT_UPDATE4
    jmp     END_UP_MOVE

COUNT_UPDATE4:
    mov     ax, count4
    add     ax, 3
    mov     count4, ax

END_UP_MOVE:
    ret

upward_moving ENDP



    DRAW_INITIAL_SQUARES PROC
        lea si, Square3
        call DRAW_BOX
        lea si, Square6
        call DRAW_BOX
        lea si, Square7
        call DRAW_BOX
        lea si, Square10
        call DRAW_BOX
        RET
    DRAW_INITIAL_SQUARES ENDP

    ;----------------------------------------------------------
    ; CLEAR_INITIAL_SQUARES: Flush squares 3,6,7,10.
    ;----------------------------------------------------------
    ; CLEAR_INITIAL_SQUARES PROC
    ;     lea si, Square3
    ;     call FLUSH_BOX
    ;     lea si, Square6
    ;     call FLUSH_BOX
    ;     lea si, Square7
    ;     call FLUSH_BOX
    ;     lea si, Square10
    ;     call FLUSH_BOX
    ;     RET
    ; CLEAR_INITIAL_SQUARES ENDP

    SITUATION_LOOP PROC
        CALL SITUATION0
        CALL SITUATION1
        CALL SITUATION2
        CALL SITUATION3
        ret
    SITUATION_LOOP ENDP

    SITUATION0 PROC
        mov var4,0
        mov var1,1
        lea si, Square9
        call DRAW_BOX
        lea si,Square11
        call DRAW_BOX   
        lea si,square6
        call draw_box     
        lea si, Square7
        call FLUSH_BOX1
        lea si, Square8
        call FLUSH_BOX1
        
        lea si, Square4
        call FLUSH_BOX1
        RET
    SITUATION0 ENDP

    SITUATION1 PROC
        mov var1,0  
        mov var3,1
        lea si, Square12
        call DRAW_BOX
        lea si,Square2
        call draw_box
        lea si, Square10
        call FLUSH_BOX1
        lea si,square11
         call FLUSH_BOX1
        lea si, Square7
        call DRAW_BOX
        lea si, Square9
        call FLUSH_BOX1
        RET
    SITUATION1 ENDP

    SITUATION2 PROC
        mov var3,0
        mov var2,1
        lea si, Square1
        call DRAW_BOX
        lea si,Square5
        call draw_box

        lea si,Square2
        call FLUSH_BOX1
        lea si, Square3
        call FLUSH_BOX1

        lea si, Square10
        call DRAW_BOX
        lea si, Square12
        call FLUSH_BOX1
        RET
    SITUATION2 ENDP

    SITUATION3 PROC
        mov var2,0
        mov var4,1
        lea si, Square4
        call DRAW_BOX
        lea si,Square5
         call FLUSH_BOX1
        lea si, Square6
        call FLUSH_BOX1
        
        lea si, Square3
        call DRAW_BOX
        lea si, Square1
        call FLUSH_BOX1
        RET
    SITUATION3 ENDP

    FILL_SCREEN PROC
        MOV CX, 0
    Fill_X:
        MOV DX, 0
    Fill_Y:
        MOV AH, 0Ch
        MOV AL, bg_color
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 200
        JL Fill_Y
        INC CX
        CMP CX, 320
        JL Fill_X
        RET
    FILL_SCREEN ENDP

    DRAW_SOLID_VERTICAL PROC
        MOV CX, 120
    VLine_X:
        MOV DX, 0
    VLine_Y:
        MOV AH, 0Ch
        MOV AL, 8     
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 200
        JL VLine_Y
        INC CX
        CMP CX, 180
        JL VLine_X
        RET
    DRAW_SOLID_VERTICAL ENDP

    DRAW_SOLID_HORIZONTAL PROC
        MOV CX, 0
    SolidHLoop:
        MOV DX, 75
    SolidHLine:
        MOV AH, 0Ch
        MOV AL, 8     ; Gray
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 125
        JL SolidHLine
        INC CX
        CMP CX, 320
        JL SolidHLoop
        RET
    DRAW_SOLID_HORIZONTAL ENDP

    DRAW_DASHED_VERTICAL PROC
        MOV DX, 0
    VDashLoop:
        MOV CX, DX
        AND CX, 0Fh
        CMP CX, 0Ah
        JAE SkipDot
        MOV AH, 0Ch
        MOV AL, 14    ; Yellow
        MOV BH, 0
        MOV CX, BX
        INT 10h
    SkipDot:
        INC DX
        CMP DX, 200
        JL VDashLoop
        RET
    DRAW_DASHED_VERTICAL ENDP

    DRAW_DASHED_HORIZONTAL PROC
        MOV CX, 0
    HDashLoop:
        MOV DX, CX
        AND DX, 0Fh
        CMP DX, 0Ah
        JAE SkipH
        MOV AH, 0Ch
        MOV AL, 14    ; Yellow
        MOV BH, 0
        MOV DX, 100
        INT 10h
    SkipH:
        INC CX
        CMP CX, 320
        JL HDashLoop
        RET
    DRAW_DASHED_HORIZONTAL ENDP

    DRAW_RECTANGLE PROC
        MOV CX, 75            ; starting x
    TopBorder:
        MOV DX, 125           ; y = 125
        MOV AH, 0Ch
        MOV AL, 14h           ; yellow color
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 121
        JL TopBorder

        MOV CX, 75            ; starting x
    BottomBorder:
        MOV DX, 150           ; y = 150
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 121
        JL BottomBorder

        MOV DX, 125           ; starting y
    LeftBorder:
        MOV CX, 75            ; x = 75
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 151
        JL LeftBorder

        MOV DX, 125           ; starting y
    RightBorder:
        MOV CX, 120           ; x = 120
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 151
        JL RightBorder

        RET
    DRAW_RECTANGLE ENDP

    DRAW_RECTANGLE2 PROC
        MOV CX, 95            ; starting x
    TopBorder2:
        MOV DX, 35            ; y = 35
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 121
        JL TopBorder2

        MOV CX, 95            ; starting x
    BottomBorder2:
        MOV DX, 70            ; y = 70
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 121
        JL BottomBorder2

        MOV DX, 35            ; starting y
    LeftBorder2:
        MOV CX, 95            ; x = 95
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 70
        JL LeftBorder2

        MOV DX, 35            ; starting y
    RightBorder2:
        MOV CX, 120           ; x = 120
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 70
        JL RightBorder2

        RET
    DRAW_RECTANGLE2 ENDP

    DRAW_RECTANGLE3 PROC
        MOV CX, 180           ; starting x
    TopBorder3:
        MOV DX, 55            ; y = 55
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 219
        JL TopBorder3

        MOV CX, 180           ; starting x
    BottomBorder3:
        MOV DX, 70            ; y = 70
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 219
        JL BottomBorder3

        MOV DX, 55            ; starting y
    LeftBorder3:
        MOV CX, 180
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 70
        JL LeftBorder3

        MOV DX, 55
    RightBorder3:
        MOV CX, 219
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 70
        JL RightBorder3

        RET
    DRAW_RECTANGLE3 ENDP
    DRAW_RECTANGLE4 PROC
        MOV CX, 180           ; starting x
    TopBorder4:
        MOV DX, 125           ; y = 125
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 206
        JL TopBorder4

        MOV CX, 180
    BottomBorder4:
        MOV DX, 165           ; y = 165
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC CX
        CMP CX, 206
        JL BottomBorder4

        MOV DX, 125
    LeftBorder4:
        MOV CX, 180
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 166
        JL LeftBorder4

        MOV DX, 125
    RightBorder4:
        MOV CX, 205
        MOV AH, 0Ch
        MOV AL, 14h
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, 166
        JL RightBorder4

        RET
    DRAW_RECTANGLE4 ENDP
    FLUSH_BOX1 PROC
        MOV CX, [SI]       ; x1
    Flush_X1:
        MOV DX, [SI+4]     ; y1
    Flush_Y1:
        MOV AH, 0Ch
        MOV AL, 15        ; background color (gray in this case)
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, [SI+6]
        JL Flush_Y1
        INC CX
        CMP CX, [SI+2]
        JL Flush_X1
        RET
    FLUSH_BOX1 ENDP

    FLUSH_BOX PROC
        MOV CX, [SI]       ; x1
    Flush_X:
        MOV DX, [SI+4]     ; y1
    Flush_Y:
        MOV AH, 0Ch
        MOV AL, 8          ; background color (gray in this case)
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, [SI+6]
        JL Flush_Y
        INC CX
        CMP CX, [SI+2]
        JL Flush_X
        RET
    FLUSH_BOX ENDP

    DRAW_BOX PROC
        MOV CX, [SI]       ; x1
    Draw_X:
        MOV DX, [SI+4]     ; y1
    Draw_Y:
        MOV AH, 0Ch
        MOV AL, [SI+8]     ; box color
        MOV BH, 0
        INT 10h
        INC DX
        CMP DX, [SI+6]
        JL Draw_Y
        INC CX
        CMP CX, [SI+2]
        JL Draw_X
        RET
    DRAW_BOX ENDP

    DELAY PROC
        MOV CX, 00FFFh
    DelayLoop:
        NOP
        LOOP DelayLoop
        RET
    DELAY ENDP

    END MAIN

