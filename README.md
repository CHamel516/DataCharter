# draw_bar: draw one filled rectangle.
#   a0 = x, a1 = height, a2 = color
# Uses only t-registers and calls nothing, so no stack needed.
draw_bar:
    li t0, 120          # t0 = baseline y (bar ends just above it)
    sub t1, t0, a1      # t1 = top row = 120 - height
    li t2, 0x20000000   # t2 = framebuffer start
    li t3, 256          # t3 = WIDTH
    addi t4, a0, 20     # t4 = x + 20 (one past the last column)

bar_row_loop:                   # one pass per row
    bge t1, t0, bar_done        # reached baseline, done
    mv t5, a0                   # t5 = column, start at x

bar_col_loop:                   # one pass per pixel in the row
    bge t5, t4, bar_next_row    # end of row
    mul t6, t1, t3              # t6 = y * WIDTH
    add t6, t6, t5              #      + x
    add t6, t6, t2              #      + 0x20000000 = pixel address
    sb a2, 0(t6)                # write color byte
    addi t5, t5, 1              # next column
    j bar_col_loop

bar_next_row:
    addi t1, t1, 1              # next row
    j bar_row_loop

bar_done:
    ret

# draw_baseline (add-on 1): white line at y = 120 from x = 10 to 169.
draw_baseline:
    li t0, 0x20000000   # framebuffer start
    li t1, 120          # y = 120
    li t2, 256          # WIDTH
    mul t1, t1, t2      # t1 = 120 * WIDTH
    add t0, t0, t1      # t0 = address of row 120
    li t3, 10           # t3 = x, start at 10
    li t4, 170          # stop at x = 170
    li t5, 1            # color 1 (white)
base_loop:
    bge t3, t4, base_done
    add t6, t0, t3      # address = row start + x
    sb t5, 0(t6)        # write pixel
    addi t3, t3, 1
    j base_loop
base_done:
    ret
