# SPDX-License-Identifier: MIT
"""What screen.cpp leaves on a 40x12 console at each snapshot: the rows, and the
attribute of some cells (column, row, Borland attribute). For macOS, Linux and Windows."""
PAD = ' ' * 9
EXPECTED = {
    'text': (['año 42', '', '    holaXY'], [(1, 1, 0x1e)]),
    'lines': (['>ño 42', '', '', '    holaXY'], [(20, 1, 0x1e), (20, 2, 0x1e)]),
    'deleted': (['>ño 42', '', '    holaXY'], []),
    'window': ([''] * 4 + [PAD + 'abcde', PAD + 'fgh', PAD + 'xyz'], [(10, 5, 0x47), (14, 7, 0x47), (15, 5, 0x07), (9, 7, 0x07)]),
    'scroll': ([''] * 4 + [PAD + 'xyz', PAD + '4', PAD + '5'], [(14, 7, 0x47)]),
    'window_edit': ([''] * 4 + [PAD + 'x', '', PAD + '4'], []),
    'cells': (['', ' AB', ' CAB', '  CD', ' ' * 19 + 'ZB', ' ' * 19 + 'CD', PAD + 'ñ é'], [(3, 3, 0x0f), (20, 6, 0x0a), (10, 7, 0x2f)]),
    'corner': ([''] * 10 + [' ' * 36 + 'abcd', ' ' * 36 + 'efg'], []),
}
