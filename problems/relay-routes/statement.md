# Relay Routes

A network of relay stations is a directed acyclic graph. Cover every station
exactly once with as few vertex-disjoint directed paths as possible. A path may
consist of a single station.

## Input

The first line contains `n m`, the number of stations and directed links
(`1 <= n <= 50000`, `0 <= m <= 300000`). The next `m` lines contain `u v`,
a link from station `u` to station `v`. Stations are numbered from 1 to `n`.
There are no repeated links, and station numbers need not be in topological
order.

## Output
 
Output must fit within 2 MiB.

Print the minimum number of paths `k`. Then print `k` records, each starting
with the number of stations in that path, followed by the stations in traversal
order. Any minimum cover is accepted.
