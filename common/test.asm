.text
.globl main
main:
    # ==========================================
    # Phase 1: Fibonacci Generator (20 Numbers)
    # ==========================================
    add  x1, x0, x0    # Address = 0
    addi x2, x0, 20    # Counter = 20
    add  x3, x0, x0    # a = 0
    addi x4, x0, 1     # b = 1

    sw   x3, 0(x1)     # Store Fib[0] = 0
    sw   x4, 4(x1)     # Store Fib[1] = 1
    addi x1, x1, 8     # Address += 8
    addi x2, x2, -2    # Counter -= 2 (18 left)

fib_loop:
    beq  x2, x0, fib_end
    add  x5, x3, x4    # c = a + b
    sw   x5, 0(x1)     # Store c
    add  x3, x0, x4    # a = b
    add  x4, x0, x5    # b = c
    addi x1, x1, 4     # Address += 4
    addi x2, x2, -1    # Counter--
    jal  x0, fib_loop  # Loop again

fib_end:
    # ==========================================
    # Phase 2: Read from Memory & Sum Array
    # ==========================================
    add  x1, x0, x0    # Address = 0
    addi x2, x0, 20    # Counter = 20
    add  x6, x0, x0    # Total Sum = 0

sum_loop:
    beq  x2, x0, sum_end
    lw   x7, 0(x1)
    add  x6, x6, x7    # Sum += x7 (Load-Use Hazard)
    addi x1, x1, 4     # Address += 4
    addi x2, x2, -1    # Counter--
    jal  x0, sum_loop

sum_end:
    # ==========================================
    # Phase 3: Function Calls & Bitwise (Count Odd)
    # ==========================================
    add  x9, x0, x0    # x9 = Address = 0
    addi x2, x0, 20    # x2 = Counter = 20
    add  x8, x0, x0    # x8 = Odd Counter = 0

odd_loop:
    lw   x7, 0(x9)            # Load number
    jal  x1, check_odd_func   # Call Function (Saves return address to x1)
    addi x9, x9, 4            # Address += 4
    addi x2, x2, -1           # Counter--
    bne  x2, x0, odd_loop     # Loop if counter != 0 (Testing BNE)
    jal  x0, end_program      # Finish program

    # --- Subroutine: Check if x7 is odd ---
check_odd_func:
    andi x10, x7, 1           # x10 = x7 & 1 (Testing ANDI)
    beq  x10, x0, return_func # If x10 == 0 (even), skip
    addi x8, x8, 1            # Odd Counter++
return_func:
    jalr x0, 0(x1)            # Return to caller (Testing JALR)

    # ==========================================
    # End of Program
    # ==========================================
end_program:
    jal  x0, end_program      # Infinite loop