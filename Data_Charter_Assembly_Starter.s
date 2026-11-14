# CPE 2300 - Data Charter / Bar Graph
# Comment-only RISC-V assembly planning scaffold
# IMPORTANT: Write all assembly instructions yourselves.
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
