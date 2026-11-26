# Quarantine Cut

An undirected network has a source at station 1 and a protected station at
station `n`. You can remove any other station for its given cost. Find a
minimum-cost set of removals that disconnects the two terminals.

## Input

The first line contains `n m` (`2 <= n <= 20000`, `0 <= m <= 120000`). The
second line contains `n` costs in station order. The terminal costs are zero,
and every other cost is between 1 and 1,000,000,000. Each of the next `m`
lines lists the two distinct endpoints of an undirected link, numbered from 1
to `n`. There are no repeated links and no direct link between the terminals.

## Output
 
Output must fit within 2 MiB.

Print the number `k` of stations to remove, followed by their IDs in any
order. The sum of their costs must be minimum. Several sets of different sizes
may have the same minimum cost, and any minimum-cost set is accepted. If the
terminals are already disconnected, print `0`. The total cost can exceed
32-bit integer range.
