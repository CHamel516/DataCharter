# CPE 2300 - Data Charter / Bar Graph
# RISC-V assembly planning scaffold — first checkpoint progress
# Partial implementation: sample values and a loop to read them.
#
# DATA PLAN
# - Define an array of five nonnegative integers.
# - Define graph dimensions and maximum supported value.
#
# PROGRAM FLOW (TODO)
# 1. Initialize graph dimensions and data pointer.
# 2. For each of five array entries:
#    a. Load the next data value.
#    b. Convert the value to a proportional bar height/length.
#    c. Calculate the bar's screen position.
#    d. Call your team's drawing routine.
# 3. Finish or repeat based on the course simulator's requirements.
#
# SUBROUTINES TO IMPLEMENT
# scale_value: convert a value to pixels using a documented scale.
# draw_bar: render a rectangle using the course framebuffer interface.
# draw_graph: iterate over the five values and draw each bar.
#
# TESTS TO RUN
# - All zeroes: no visible filled bars.
# - Equal values: equal-height bars.
# - Increasing values: monotonically increasing bar heights.
# - Maximum value: bar stays within the graph area.
# - Check register preservation and return addresses.

# CHECKPOINT PROGRESS: initialize and read five sample values
# Graph drawing and scaling are still TODO.
.data
values: .word 2, 4, 6, 8, 10

.text
.globl main
main:
    la t0, values       # pointer to the first value
    li t1, 5            # number of values to read

read_values:
    beqz t1, done       # stop after five values
    lw t2, 0(t0)        # load current value
    addi t0, t0, 4      # advance to next array entry
    addi t1, t1, -1     # one fewer value remaining
    j read_values

done:
    # TODO: scale values and draw bars in a future checkpoint
    li a7, 10           # exit in RARS
    ecall
