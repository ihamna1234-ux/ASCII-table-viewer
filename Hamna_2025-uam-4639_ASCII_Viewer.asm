; ASCII TABLE VIEWER  (emu8086)
; Shows characters 32..126 with DECIMAL and HEX codes,
; then lets you press any key to look up its code.

.model small
.stack 100h

.data
heading db '                          ASCII TABLE VIEWER', 13, 10, '$'
header  db 'DEC  HX   CH | DEC  HX   CH | DEC  HX   CH | DEC  HX   CH | DEC  HX   CH | ', 13, 10, '$'
line    db '---------------------------------------------------------------------------', 13, 10, '$'
prompt  db 'Press any key to look it up (ESC = exit)', 13, 10, '$'
result  db 13, 'You pressed ->  $'
newline db 13, 10, '$'
sep     db '  | $'
info    db '032  20   $'        ; positions 0-2 = decimal, 5-6 = hex
curchar    db 32                   ; current character
key     db 0                    ; key typed by the user

.code
main proc
    mov ax, @data
    mov ds, ax

    lea dx, heading
    mov ah, 09h
    int 21h
    lea dx, header
    int 21h
    lea dx, line
    int 21h

    ; ---------- PART 1: print the table ----------
    call reset
    mov cx, 95              ; 95 characters (32 to 126)
    mov bl, 0               ; counts columns

table_loop:
    call print_cell
    call next_code
    inc bl
    cmp bl, 5               ; 5 columns done?
    jne same_row
    lea dx, newline
    mov ah, 09h
    int 21h
    mov bl, 0
same_row:
    loop table_loop

    ; ---------- PART 2: key lookup ----------
    lea dx, prompt
    mov ah, 09h
    int 21h

wait_key:
    mov ah, 00h             ; wait for a key, it comes in AL
    int 16h
    cmp al, 27              ; ESC?
    je quit
    cmp al, 32              ; ignore keys not in the table
    jb wait_key
    cmp al, 126
    ja wait_key
    mov key, al

    call reset              ; start again from 32
find:
    mov al, key
    cmp curchar, al
    je found
    call next_code
    jmp find

found:
    lea dx, result
    mov ah, 09h
    int 21h
    call print_cell
    jmp wait_key

quit:
    mov ah, 4Ch
    int 21h
main endp

; ----- go back to the first character (32) -----
reset proc
    mov curchar, 32
    mov info[0], '0'
    mov info[1], '3'
    mov info[2], '2'
    mov info[5], '2'
    mov info[6], '0'
    ret
reset endp

; ----- print one entry: decimal, hex, character -----
print_cell proc
    lea dx, info
    mov ah, 09h
    int 21h
    mov dl, curchar
    mov ah, 02h
    int 21h
    lea dx, sep
    mov ah, 09h
    int 21h
    ret
print_cell endp

; ----- move to the next character -----
next_code proc
    inc curchar

    ; add 1 to the decimal text
    inc info[2]
    cmp info[2], ':'        ; ':' comes right after '9'
    jne do_hex
    mov info[2], '0'        ; carry to tens
    inc info[1]
    cmp info[1], ':'
    jne do_hex
    mov info[1], '0'        ; carry to hundreds
    inc info[0]

do_hex:
    ; add 1 to the hex text
    inc info[6]
    cmp info[6], ':'        ; after '9' comes 'A'
    jne check_f
    mov info[6], 'A'
    jmp done
check_f:
    cmp info[6], 'G'        ; after 'F' go back to '0'
    jne done
    mov info[6], '0'
    inc info[5]
done:
    ret
next_code endp

end main
