# CPE 2300 - Data Charter / Bar Graph
# Draws a 5-bar graph into the memory-mapped framebuffer.
#
# FRAMEBUFFER (memory-mapped I/O)
#   Starts at 0x20000000, one byte per pixel (the byte is the color).
#   Pixel (x, y) is at address 0x20000000 + y*WIDTH + x
#   WIDTH = 256
#
# BAR LAYOUT
#   Bars are 20 pixels wide, at x = 20, 50, 80, 110, 140.
#   They sit on a baseline at y = 120 and grow upward.

.data
values: .word 2, 4, 6, 8, 10        # data to graph (change for tests)
colors: .word 2, 3, 4, 5, 6         # add-on 2: one color per bar

.text
.globl main
main:
    jal ra, draw_graph      # draw all five bars
    jal ra, draw_baseline   # add-on 1: line under the bars
    li a7, 10               # exit
    ecall

# draw_graph: for each value, scale it and draw a bar.
# It calls other functions, so it saves ra and the s-registers it uses.
draw_graph:
    addi sp, sp, -32    # make room on the stack
    sw ra, 0(sp)        # save return address
    sw s0, 4(sp)        # save s0 (array pointer)
    sw s1, 8(sp)        # save s1 (counter)
    sw s2, 12(sp)       # save s2 (x position)
    sw s3, 16(sp)       # save s3 (color pointer)

    la s0, values       # s0 = pointer to first value
    li s1, 5            # s1 = bars left to draw
    li s2, 20           # s2 = x of first bar
    la s3, colors       # s3 = pointer to first color

graph_loop:
    beqz s1, graph_done # no bars left, stop
    lw a0, 0(s0)        # a0 = current value
    jal ra, scale_value # a0 = height in pixels
    mv a1, a0           # a1 = height
    mv a0, s2           # a0 = x
    lw a2, 0(s3)        # a2 = color for this bar
    jal ra, draw_bar    # draw the bar
    addi s0, s0, 4      # next value
    addi s3, s3, 4      # next color
    addi s2, s2, 30     # next x (20 wide + 10 gap)
    addi s1, s1, -1     # one fewer bar left
    j graph_loop

graph_done:
    lw ra, 0(sp)        # restore everything we saved
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    addi sp, sp, 32     # give the stack space back
    ret

# scale_value: height = value * 100 / 10
#   in:  a0 = value (0..10)
#   out: a0 = height in pixels (capped at 100)
scale_value:
    li t0, 100          # t0 = max height
    mul a0, a0, t0      # a0 = value * 100
    li t1, 10           # t1 = max value
    div a0, a0, t1      # a0 = value * 100 / 10
    ble a0, t0, scale_done  # if height <= 100, done
    mv a0, t0           # otherwise cap it at 100
scale_done:
    ret

# =========================================================================
# draw_bar: TODO - draw one filled rectangle (one bar)
#   Inputs:  a0 = x (left column), a1 = height in pixels, a2 = color
#   Rules:   use ONLY t-registers and call nothing, so no stack is needed.
#
#   Setup:
#     - t0 = baseline y = 120 (the bar stops just above this row)
#     - t1 = top row y = 120 - height
#     - t2 = framebuffer start = 0x20000000
#     - t3 = WIDTH = 256
#     - t4 = x + 20 = one past the last column (bars are 20 wide)
#
#   Outer loop (rows): while y < 120
#     - start the column counter t5 at x
#     Inner loop (columns): while column < x + 20
#       - pixel address = 0x20000000 + y*WIDTH + column   (use mul, add)
#       - store the color byte there with sb
#       - column = column + 1
#     - after the row is done: y = y + 1
#   When y reaches 120, ret.
#   (height 0 -> top row is already 120, so nothing is drawn)
# =========================================================================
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
# =========================================================================
# draw_baseline: TODO (add-on 1) - white line under the bars
#   - Row address = 0x20000000 + 120*WIDTH  (the baseline row)
#   - Loop x from 10 up to 169:
#       - store color 1 (white) at row address + x with sb
#   - Uses only t-registers, so no stack needed. ret when done.
# =========================================================================
draw_baseline:
    ret                 # placeholder so the program still assembles
