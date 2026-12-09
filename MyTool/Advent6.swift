//
//  Advent6.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

struct Advent6 {
    
    struct Node: Hashable {
        let id: Int
        var connections: Set<Int>
        
        init(id: Int, connections: Set<Int>) {
            self.id = id
            self.connections = connections
        }
        
        static func == (lhs: Node, rhs: Node) -> Bool {
            lhs.id == rhs.id
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
    }
    
    let testInput =
    """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """
    
    func run() {
        partA(input: advent6Input)
        partB(input: advent6Input)
    }
    
    private func partA(input: String) {
        guard let grid = layout(nodes: parse(input: input)) else {
            print("6a: Could not build a complete square grid")
            return
        }
        print("6a: \(grid[grid.count / 2][grid.count / 2])")
    }

    private func partB(input: String) {
        guard let original = layout(nodes: parse(input: input)) else {
            print("6b: Could not build a complete square grid")
            return
        }

        var grid = original
        for flipped in [false, true] {
            grid = flipped ? horizontalFlip(grid: original) : original
            for _ in 0..<4 {
                if let offset = alignmentOffset(grid: grid),
                   let target = coordsFrom(id: 2026, grid: grid) {
                    print("6b: \(target.x + offset.x),\(target.y + offset.y)")
                    return
                }
                grid = rotate(grid: grid)
            }
        }
        print("6b: No alignment matches all three known coordinates")
    }

    private func parse(input: String) -> Set<Node> {
        var connections: [Int: Set<Int>] = [:]
        for line in input.split(separator: "\n") {
            let parts = line.split(separator: "-")
            guard parts.count == 2,
                  let id = Int(parts[0]),
                  !parts[1].isEmpty else { return [] }
            
            let links = parts[1].split(separator: ",")
            for link in links {
                guard let linkedID = Int(link),
                      linkedID != id else { return [] }
                connections[id, default: []].insert(linkedID)
                connections[linkedID, default: []].insert(id)
            }
        }
        return Set(connections.map { Node(id: $0.key, connections: $0.value) })
    }

    private func layout(nodes: Set<Node>) -> [[Int]]? {
        let side = Int(sqrt(Double(nodes.count)))
        guard side >= 2, side * side == nodes.count else { return nil }
        let byID = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
        
        // Start with the same corner on every run for reproducibility.
        guard let corner = nodes
            .filter({ $0.connections.count == 2 })
            .min(by: { $0.id < $1.id }) else {
            return nil
        }

        var grid = Array(repeating: Array(repeating: 0, count: side), count: side)
        var used: Set<Int> = [corner.id]
        grid[0][0] = corner.id

        for row in 0..<side {
            for col in 0..<side where row != 0 || col != 0 {
                var neighbours: [Int] = []
                if row > 0 { neighbours.append(grid[row - 1][col]) }
                if col > 0 { neighbours.append(grid[row][col - 1]) }
                
                // Corners have two connections, edges three, and the rest four.
                let expectedDegree = 4
                - (row == 0 ? 1 : 0)
                - (row == side - 1 ? 1 : 0)
                - (col == 0 ? 1 : 0)
                - (col == side - 1 ? 1 : 0)
                
                guard let first = neighbours.first, let adjacent = byID[first]?.connections else { return nil }
                let candidates = adjacent.filter { id in
                    guard let node = byID[id] else { return false }
                    return !used.contains(id) && node.connections.count == expectedDegree
                        && neighbours.allSatisfy { node.connections.contains($0) }
                }.sorted()
                guard let id = candidates.first, candidates.count == 1 || (row == 0 && col == 1) else {
                    return nil
                }
                grid[row][col] = id
                used.insert(id)
            }
        }

        return used.count == nodes.count ? grid : nil
    }

    /// Returns the square grid rotated 90 degrees anticlockwise.
    func rotate(grid: [[Int]]) -> [[Int]] {
        guard grid.allSatisfy({ $0.count == grid.count }) else { return grid }
        let side = grid.count
        var rotated = Array(repeating: Array(repeating: 0, count: side), count: side)
        for row in 0..<side {
            for col in 0..<side {
                rotated[side - 1 - col][row] = grid[row][col]
            }
        }
        return rotated
    }

    func horizontalFlip(grid: [[Int]]) -> [[Int]] {
        grid.map { $0.reversed() }
    }

    private func alignmentOffset(grid: [[Int]]) -> (x: Int, y: Int)? {
        // Known coordinates: 1 = (47, 30), 2 = (29, 59), 3 = (56, 35).
        let known = [(id: 1, x: 47, y: 30), (id: 2, x: 29, y: 59), (id: 3, x: 56, y: 35)]
        guard let first = known.first, let position = coordsFrom(id: first.id, grid: grid) else { return nil }
        let offset = (x: first.x - position.x, y: first.y - position.y)
        for point in known {
            guard let position = coordsFrom(id: point.id, grid: grid),
                  position.x + offset.x == point.x,
                  position.y + offset.y == point.y else { return nil }
        }
        return offset
    }

    func coordsFrom(id: Int, grid: [[Int]]) -> (x: Int, y: Int)? {
        for (row, values) in grid.enumerated() {
            if let col = values.firstIndex(of: id) {
                return (x: col, y: row)
            }
        }
        return nil
    }
}
