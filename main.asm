; call compare bases
; parse base and number
; skip word
; Enhanced Terminal with HEX, BIN, ECHO, and Arithmetic Functions
; Group Project - Assembly Terminal
; Build with: MASM and Irvine32 library

INCLUDE Irvine32.inc

.data
    ; Main program variables
    inputBuffer    BYTE 128 DUP(0)      ; Buffer for user input
    byteCount      DWORD ?              ; Number of characters read
    
    ; Strings and messages
    prompt         BYTE "ASM_TERMINAL> ", 0
    welcomeMsg     BYTE "Assembly Terminal v2.0 - Type 'HELP' for commands", 13, 10, 0
    helpMsg        BYTE "Available commands: CLS, HELP, EXIT, HEX <number>, BIN <number>, ECHO <text>", 13, 10, 0
    helpMsg2       BYTE "               ADD/SUB/MUL/DIV <base1> <num1> <base2> <num2>", 13, 10, 0
    helpMsg3       BYTE "               Example: ADD HEX A DEC 10 -> Result: 20 (14h, 10100b)", 13, 10, 0
    unknownCmdMsg  BYTE "Error: Unknown command. Type 'HELP' for available commands.", 13, 10, 0
    goodbyeMsg     BYTE "Goodbye!", 13, 10, 0
    hexPrefix      BYTE "0x", 0
    binPrefix      BYTE "b", 0
    space          BYTE " ", 0
    invalidNumberMsg BYTE "Error: Invalid number format", 13, 10, 0
    missingArgMsg  BYTE "Error: Missing argument.", 13, 10, 0
    echoEmptyMsg   BYTE "ECHO: ", 0
    resultMsg      BYTE "Result: ", 0
    divByZeroMsg   BYTE "Error: Division by zero", 13, 10, 0
    arithmeticUsage BYTE "Usage: ADD/SUB/MUL/DIV <base1> <num1> <base2> <num2>", 13, 10, 0
    arithmeticExample BYTE "Example: ADD HEX A DEC 10", 13, 10, 0
    
    ; Command strings
    cmdExit        BYTE "EXIT", 0
    cmdCls         BYTE "CLS", 0
    cmdHelp        BYTE "HELP", 0
    cmdHex         BYTE "HEX", 0
    cmdBin         BYTE "BIN", 0
    cmdEcho        BYTE "ECHO", 0
    cmdAdd         BYTE "ADD", 0
    cmdSub         BYTE "SUB", 0
    cmdMul         BYTE "MUL", 0
    cmdDiv         BYTE "DIV", 0
    
    ; Base strings
    baseHex        BYTE "HEX", 0
    baseDec        BYTE "DEC", 0
    baseBin        BYTE "BIN", 0

    ; Temporary buffers
    tempBuffer     BYTE 32 DUP(0)
    numberBuffer   BYTE 16 DUP(0)

.code
main PROC
    ; Initialize terminal
    call Clrscr          ; Clear screen
    mov edx, OFFSET welcomeMsg
    call WriteString     ; Display welcome message

main_loop:
    ; Display prompt
    mov edx, OFFSET prompt
    call WriteString
    
    ; Get user input
    mov edx, OFFSET inputBuffer
    mov ecx, SIZEOF inputBuffer
    call ReadString
    mov byteCount, eax   ; Save number of characters read
    
    ; Check if input is empty
    cmp byteCount, 0
    je main_loop
    
    ; Process commands - Check for EXIT first
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdExit
    call CompareCommand
    je execute_exit
    
    ; Check for CLS
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdCls
    call CompareCommand
    je execute_cls
    
    ; Check for HELP
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdHelp
    call CompareCommand
    je execute_help
    
    ; Check for HEX
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdHex
    call CompareCommand
    je execute_hex
    
    ; Check for BIN
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdBin
    call CompareCommand
    je execute_bin
    
    ; Check for ECHO
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdEcho
    call CompareCommand
    je execute_echo
    
    ; Check for ADD
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdAdd
    call CompareCommand
    je execute_add
    
    ; Check for SUB
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdSub
    call CompareCommand
    je execute_sub
    
    ; Check for MUL
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdMul
    call CompareCommand
    je execute_mul
    
    ; Check for DIV
    mov esi, OFFSET inputBuffer
    mov edi, OFFSET cmdDiv
    call CompareCommand
    je execute_div
    
    ; If no command matched, show error
    mov edx, OFFSET unknownCmdMsg
    call WriteString
    jmp main_loop

execute_exit:
    mov edx, OFFSET goodbyeMsg
    call WriteString
    INVOKE ExitProcess, 0

execute_cls:
    call Clrscr
    jmp main_loop

execute_help:
    mov edx, OFFSET helpMsg
    call WriteString
    mov edx, OFFSET helpMsg2
    call WriteString
    mov edx, OFFSET helpMsg3
    call WriteString
    jmp main_loop

execute_hex:
    call HexCommand
    jmp main_loop

execute_bin:
    call BinCommand
    jmp main_loop

execute_echo:
    call EchoCommand
    jmp main_loop

execute_add:
    mov al, '+'         ; Operation code for addition
    call ArithmeticCommand
    jmp main_loop

execute_sub:
    mov al, '-'         ; Operation code for subtraction
    call ArithmeticCommand
    jmp main_loop

execute_mul:
    mov al, '*'         ; Operation code for multiplication
    call ArithmeticCommand
    jmp main_loop

execute_div:
    mov al, '/'         ; Operation code for division
    call ArithmeticCommand
    jmp main_loop

main ENDP

; CompareCommand procedure
; Compares the input buffer with a command string
; Input: ESI = offset of input buffer, EDI = offset of command string
; Output: ZF set if equal, ZF clear if not equal
CompareCommand PROC
    push esi
    push edi
    push eax
    push ebx

compare_loop:
    mov al, [esi]        ; Get character from input
    mov bl, [edi]        ; Get character from command
    
    ; Check if we reached end of command string
    cmp bl, 0
    je check_input_end
    
    ; Stop if we hit carriage return, line feed, space, or null in input
    cmp al, 13
    je not_equal
    cmp al, 10
    je not_equal
    cmp al, ' '
    je not_equal
    cmp al, 0
    je not_equal
    
    ; Convert to uppercase for case-insensitive comparison
    cmp al, 'a'
    jb not_lower1
    cmp al, 'z'
    ja not_lower1
    sub al, 32           ; Convert lowercase to uppercase
not_lower1:
    
    cmp bl, 'a'
    jb not_lower2
    cmp bl, 'z'
    ja not_lower2
    sub bl, 32           ; Convert lowercase to uppercase
not_lower2:
    
    ; Compare characters
    cmp al, bl
    jne not_equal
    
    ; Move to next characters
    inc esi
    inc edi
    jmp compare_loop

check_input_end:
    ; Check if input also ended or has space/terminator
    mov al, [esi]
    cmp al, 0            ; End of string
    je equal
    cmp al, 13           ; Carriage return
    je equal
    cmp al, 10           ; Line feed
    je equal
    cmp al, ' '          ; Space
    je equal
    ; If we get here, input has more characters but command ended
    jmp not_equal
    
not_equal:
    pop ebx
    pop eax
    pop edi
    pop esi
    mov al, 1            ; Clear zero flag by setting AL to non-zero
    test al, al          ; This clears ZF
    ret

equal:
    pop ebx
    pop eax
    pop edi
    pop esi
    xor eax, eax         ; Set zero flag
    ret

CompareCommand ENDP

; HexCommand procedure
; Converts decimal argument to hexadecimal
; Usage: HEX <decimal_number>
HexCommand PROC
    pushad
    
    ; Skip the command to get to the argument
    mov esi, OFFSET inputBuffer
    call SkipCommand
    
    ; Check if there's an argument
    mov al, [esi]
    cmp al, 0
    je missing_argument_hex
    cmp al, 13
    je missing_argument_hex
    cmp al, 10
    je missing_argument_hex
    
    ; Convert string to number
    call ParseDecimalNumber
    jc invalid_number_hex
    
    ; Convert to hex and display
    mov edx, OFFSET hexPrefix
    call WriteString
    call WriteHex
    call Crlf
    jmp hex_done
    
missing_argument_hex:
    mov edx, OFFSET missingArgMsg
    call WriteString
    jmp hex_done
    
invalid_number_hex:
    mov edx, OFFSET invalidNumberMsg
    call WriteString
    
hex_done:
    popad
    ret
HexCommand ENDP

; BinCommand procedure
; Converts decimal argument to binary
; Usage: BIN <decimal_number>
BinCommand PROC
    pushad
    
    ; Skip the command to get to the argument
    mov esi, OFFSET inputBuffer
    call SkipCommand
    
    ; Check if there's an argument
    mov al, [esi]
    cmp al, 0
    je missing_argument_bin
    cmp al, 13
    je missing_argument_bin
    cmp al, 10
    je missing_argument_bin
    
    ; Convert string to number
    call ParseDecimalNumber
    jc invalid_number_bin
    
    ; Convert to binary and display
    mov edx, OFFSET binPrefix
    call WriteString
    call WriteBin
    call Crlf
    jmp bin_done
    
missing_argument_bin:
    mov edx, OFFSET missingArgMsg
    call WriteString
    jmp bin_done
    
invalid_number_bin:
    mov edx, OFFSET invalidNumberMsg
    call WriteString
    
bin_done:
    popad
    ret
BinCommand ENDP

; EchoCommand procedure
; Prints everything after "ECHO" as text
; Usage: ECHO <any text>
; Treats Enter key as delimiter (stops at CR/LF)
EchoCommand PROC
    pushad
    
    ; Skip the command to get to the argument
    mov esi, OFFSET inputBuffer
    call SkipCommand
    
    ; Check if there's any text after ECHO
    mov al, [esi]
    cmp al, 0
    je echo_empty
    cmp al, 13
    je echo_empty
    cmp al, 10
    je echo_empty
    
    ; Print the text (everything until CR/LF/null)
    call PrintUntilDelimiter
    call Crlf
    jmp echo_done
    
echo_empty:
    ; If no arguments, just print "ECHO: "
    mov edx, OFFSET echoEmptyMsg
    call WriteString
    call Crlf
    
echo_done:
    popad
    ret
EchoCommand ENDP

; ArithmeticCommand procedure - FIXED DIVISION BUG
; Handles ADD, SUB, MUL, DIV operations with mixed bases
; Input: AL = operation character ('+', '-', '*', '/')
ArithmeticCommand PROC
    pushad
    
    ; Save operation
    mov bl, al
    
    ; Skip the command to get to the arguments
    mov esi, OFFSET inputBuffer
    call SkipCommand
    
    ; Parse first base and number
    call ParseBaseAndNumber
    jc arithmetic_error
    mov ecx, eax        ; ECX = first number
    
    ; Parse second base and number
    call ParseBaseAndNumber
    jc arithmetic_error
    mov edx, eax        ; EDX = second number
    
    ; Perform the operation based on BL
    cmp bl, '+'
    je do_addition
    cmp bl, '-'
    je do_subtraction
    cmp bl, '*'
    je do_multiplication
    cmp bl, '/'
    je do_division
    jmp arithmetic_error
    
do_addition:
    mov eax, ecx
    add eax, edx
    jmp display_result
    
do_subtraction:
    mov eax, ecx
    sub eax, edx
    jmp display_result
    
do_multiplication:
    mov eax, ecx
    imul eax, edx
    jmp display_result
    
do_division:
    ; Check for division by zero
    cmp edx, 0
    je division_by_zero
    
    ; Save divisor (second number) temporarily
    push edx            ; Save divisor on stack
    
    ; Set up dividend
    mov eax, ecx        ; First number in EAX (dividend low)
    cdq                 ; Sign extend EAX into EDX:EAX (64-bit dividend)
    
    ; Divide by the saved divisor
    pop ebx             ; Get divisor from stack into EBX
    idiv ebx            ; Divide EDX:EAX by EBX
    
    ; Result in EAX, remainder in EDX (we ignore remainder)
    jmp display_result
    
division_by_zero:
    mov edx, OFFSET divByZeroMsg
    call WriteString
    jmp arithmetic_done
    
display_result:
    ; Save the result before any output functions
    push eax            ; Save result on stack
    
    ; Display result in all three bases
    mov edx, OFFSET resultMsg
    call WriteString
    
    ; Display decimal (restore result first)
    pop eax             ; Restore result from stack
    push eax            ; Save it again for hex/binary
    call WriteDec
    mov al, ' '
    call WriteChar
    
    ; Display hexadecimal in parentheses
    mov al, '('
    call WriteChar
    mov edx, OFFSET hexPrefix
    call WriteString
    pop eax             ; Restore result for hex
    push eax            ; Save it again for binary
    call WriteHex
    mov al, 'h'
    call WriteChar
    mov al, ','
    call WriteChar
    mov al, ' '
    call WriteChar
    
    ; Display binary in parentheses
    mov edx, OFFSET binPrefix
    call WriteString
    pop eax             ; Restore result for binary
    call WriteBin
    mov al, 'b'
    call WriteChar
    mov al, ')'
    call WriteChar
    call Crlf
    jmp arithmetic_done
    
arithmetic_error:
    mov edx, OFFSET arithmeticUsage
    call WriteString
    mov edx, OFFSET arithmeticExample
    call WriteString
    
arithmetic_done:
    popad
    ret
ArithmeticCommand ENDP

; ParseBaseAndNumber procedure - FIXED VERSION
; Parses a base specifier (HEX, DEC, BIN) followed by a number
; Input: ESI = current position in input buffer
; Output: EAX = converted number, CF = 0 if success, CF = 1 if error
;         ESI = updated position after parsing
ParseBaseAndNumber PROC
    push ebx
    push ecx
    push edx
    push edi
    
    ; Skip leading spaces
    call SkipSpaces
    
    ; Check which base we have
    mov edi, OFFSET baseHex
    call CompareBase
    je parse_hex_number
    
    mov edi, OFFSET baseDec
    call CompareBase
    je parse_dec_number
    
    mov edi, OFFSET baseBin
    call CompareBase
    je parse_bin_number
    
    ; No valid base found
    stc
    jmp parse_base_done
    
parse_hex_number:
    ; Skip the base word and spaces
    call SkipWord
    call SkipSpaces
    
    ; Parse hexadecimal number
    call ParseHexNumber
    jmp parse_base_done
    
parse_dec_number:
    ; Skip the base word and spaces
    call SkipWord
    call SkipSpaces
    
    ; Parse decimal number
    call ParseDecimalNumber
    jmp parse_base_done
    
parse_bin_number:
    ; Skip the base word and spaces
    call SkipWord
    call SkipSpaces
    
    ; Parse binary number
    call ParseBinNumber
    
parse_base_done:
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
ParseBaseAndNumber ENDP

; CompareBase procedure - FIXED VERSION
; Compares string at ESI with base string at EDI
; Input: ESI = input position, EDI = base string
; Output: ZF set if equal
CompareBase PROC
    push eax
    push ebx
    push esi
    push edi
    
    mov esi, esi        ; Keep original ESI for comparison
    
compare_base_loop:
    mov al, [esi]
    mov bl, [edi]
    
    ; Check if we reached end of base string
    cmp bl, 0
    je check_base_end
    
    ; Stop if we hit delimiter in input
    cmp al, 0
    je not_equal_base
    cmp al, ' '
    je not_equal_base
    cmp al, 13
    je not_equal_base
    cmp al, 10
    je not_equal_base
    
    ; Convert to uppercase for case-insensitive comparison
    cmp al, 'a'
    jb not_lower_base1
    cmp al, 'z'
    ja not_lower_base1
    sub al, 32
not_lower_base1:
    
    cmp bl, 'a'
    jb not_lower_base2
    cmp bl, 'z'
    ja not_lower_base2
    sub bl, 32
not_lower_base2:
    
    ; Compare characters
    cmp al, bl
    jne not_equal_base
    
    ; Move to next characters
    inc esi
    inc edi
    jmp compare_base_loop

check_base_end:
    ; Check if input also ended or has space/terminator
    mov al, [esi]
    cmp al, 0
    je equal_base
    cmp al, ' '
    je equal_base
    cmp al, 13
    je equal_base
    cmp al, 10
    je equal_base
    
not_equal_base:
    pop edi
    pop esi
    pop ebx
    pop eax
    cmp al, 1        ; Clear zero flag
    ret

equal_base:
    pop edi
    pop esi
    pop ebx
    pop eax
    xor eax, eax     ; Set zero flag
    ret
CompareBase ENDP

; SkipWord procedure
; Skips a word in the input
; Input: ESI = current position
; Output: ESI = position after word
SkipWord PROC
    push eax
    
skip_word_loop:
    mov al, [esi]
    cmp al, 0
    je skip_word_done
    cmp al, ' '
    je skip_word_done
    cmp al, 13
    je skip_word_done
    cmp al, 10
    je skip_word_done
    inc esi
    jmp skip_word_loop
    
skip_word_done:
    pop eax
    ret
SkipWord ENDP

; ParseHexNumber procedure - FIXED VERSION
; Parses a hexadecimal number from string at ESI
; Input: ESI = pointer to hex string
; Output: EAX = number, CF = 0 if success, CF = 1 if error
ParseHexNumber PROC
    push ebx
    push ecx
    push edx
    
    xor eax, eax        ; Clear result
    xor ebx, ebx        ; Clear temporary
    mov ecx, 16         ; Base 16
    
parse_hex_loop:
    mov bl, [esi]
    
    ; Check for end of number
    cmp bl, 0
    je parse_hex_success
    cmp bl, ' '
    je parse_hex_success
    cmp bl, 13
    je parse_hex_success
    cmp bl, 10
    je parse_hex_success
    
    ; Convert character to uppercase
    cmp bl, 'a'
    jb not_lower_hex
    cmp bl, 'z'
    ja not_lower_hex
    sub bl, 32
not_lower_hex:
    
    ; Check if hex digit (0-9, A-F)
    cmp bl, '0'
    jb parse_hex_error
    cmp bl, '9'
    jbe is_digit_hex
    cmp bl, 'A'
    jb parse_hex_error
    cmp bl, 'F'
    ja parse_hex_error
    
    ; Convert A-F to 10-15
    sub bl, 'A' - 10
    jmp add_digit_hex
    
is_digit_hex:
    sub bl, '0'
    
add_digit_hex:
    ; Add digit to result
    imul eax, ecx
    jo parse_hex_error
    add eax, ebx
    jc parse_hex_error
    
    inc esi
    jmp parse_hex_loop

parse_hex_success:
    clc
    jmp parse_hex_done

parse_hex_error:
    stc

parse_hex_done:
    pop edx
    pop ecx
    pop ebx
    ret
ParseHexNumber ENDP

; ParseBinNumber procedure - FIXED VERSION
; Parses a binary number from string at ESI
; Input: ESI = pointer to binary string
; Output: EAX = number, CF = 0 if success, CF = 1 if error
ParseBinNumber PROC
    push ebx
    push ecx
    push edx
    
    xor eax, eax        ; Clear result
    xor ebx, ebx        ; Clear temporary
    mov ecx, 2          ; Base 2
    
parse_bin_loop:
    mov bl, [esi]
    
    ; Check for end of number
    cmp bl, 0
    je parse_bin_success
    cmp bl, ' '
    je parse_bin_success
    cmp bl, 13
    je parse_bin_success
    cmp bl, 10
    je parse_bin_success
    
    ; Check if binary digit (0 or 1)
    cmp bl, '0'
    jb parse_bin_error
    cmp bl, '1'
    ja parse_bin_error
    
    ; Convert to 0 or 1
    sub bl, '0'
    
    ; Add digit to result
    imul eax, ecx
    jo parse_bin_error
    add eax, ebx
    jc parse_bin_error
    
    inc esi
    jmp parse_bin_loop

parse_bin_success:
    clc
    jmp parse_bin_done

parse_bin_error:
    stc

parse_bin_done:
    pop edx
    pop ecx
    pop ebx
    ret
ParseBinNumber ENDP

; PrintUntilDelimiter procedure
; Prints text from ESI until it encounters CR, LF, or null
; Input: ESI = pointer to text
PrintUntilDelimiter PROC
    push eax
    push edx
    
print_loop:
    mov al, [esi]
    
    ; Stop at delimiters
    cmp al, 0
    je print_done
    cmp al, 13
    je print_done
    cmp al, 10
    je print_done
    
    ; Print the character
    call WriteChar
    
    ; Move to next character
    inc esi
    jmp print_loop

print_done:
    pop edx
    pop eax
    ret
PrintUntilDelimiter ENDP

; SkipCommand procedure
; Skips the command part and moves ESI to the argument
; Input: ESI = offset of input buffer
; Output: ESI = offset of argument (after command and spaces)
SkipCommand PROC
    push eax
    
skip_command_loop:
    mov al, [esi]
    cmp al, 0
    je skip_done
    cmp al, ' '
    je skip_spaces
    cmp al, 13
    je skip_done
    cmp al, 10
    je skip_done
    inc esi
    jmp skip_command_loop

skip_spaces:
    inc esi
    mov al, [esi]
    cmp al, ' '
    je skip_spaces
    
skip_done:
    pop eax
    ret
SkipCommand ENDP

; SkipSpaces procedure
; Skips spaces in ESI
SkipSpaces PROC
skip_loop:
    mov al, [esi]
    cmp al, 0
    je done_skip
    cmp al, ' '
    jne done_skip
    inc esi
    jmp skip_loop
done_skip:
    ret
SkipSpaces ENDP

; ParseDecimalNumber procedure - FIXED VERSION
; Converts string at ESI to number in EAX
; Input: ESI = pointer to number string
; Output: EAX = number, CF = 1 if error, CF = 0 if success
ParseDecimalNumber PROC
    push ebx
    push ecx
    push edx
    
    xor eax, eax        ; Clear result    ;mov eax, 0
    xor ebx, ebx        ; Clear temporary
    mov ecx, 10         ; Base 10
    
parse_loop:
    mov bl, [esi]
    
    ; Check for end of number
    cmp bl, 0
    je parse_success
    cmp bl, ' '
    je parse_success
    cmp bl, 13
    je parse_success
    cmp bl, 10
    je parse_success
    
    ; Check if digit
    cmp bl, '0' ; [0-9]
    jb parse_error
    cmp bl, '9'
    ja parse_error
    
    ; Convert digit and add to result
    sub bl, '0'
    imul eax, ecx       ; Multiply current result by 10
    jo parse_error      ; Check for overflow
    add eax, ebx        ; Add new digit
    jc parse_error      ; Check for carry (overflow)
    
    inc esi
    jmp parse_loop

parse_success:
    clc                 ; Clear carry flag = success
    jmp parse_done

parse_error:
    stc                 ; Set carry flag = error

parse_done:
    pop edx
    pop ecx
    pop ebx
    ret
ParseDecimalNumber ENDP

END main
