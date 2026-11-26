# Balanced Grid

Assign directions to the cables in a power network so every junction has the
same number of incoming and outgoing cables. Some cables have a fixed
direction. Parallel cables are distinct, and the network may be disconnected.

## Input

The first line contains `n m` (`1 <= n <= 100000`, `0 <= m <= 300000`). Each
of the next `m` lines gives `u v d`, where `u` and `v` are distinct junctions
numbered from 1 to `n`. If `d = 0` the cable must go from `u` to `v`. If
`d = 1` it must go from `v` to `u`. If `d = -1` either direction is allowed.
A balanced orientation respecting every fixed direction is guaranteed to exist.

## Output

Output must fit within 2 MiB.

Print exactly `m` integers in input order. For a cable listed as `u v d`,
print `0` to direct it from `u` to `v`, or `1` for the reverse direction.
Any balanced orientation respecting the fixed directions is accepted.
For `m = 0`, print no integers.
