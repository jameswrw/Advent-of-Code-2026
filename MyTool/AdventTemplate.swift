//
//  AdventTemplate.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

class Advent6 {
    
    struct Node: Hashable {
        let id: Int
        var connections: Set<Int>
        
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
    
    var nodes: Set<Node>?
    var grid: [[Int]]?
    
    func run() {
        partA(input: testInput)
        partB()
    }
    
    private func partA(input: String) {
        nodes = parse(input: input)
        guard let nodes else {
            print("5a: Failed to parse")
            return
        }
        
        let sideLength = Int(sqrt(Double(nodes.count)))
        grid = [[Int]].init(repeating: [Int].init(repeating: 0, count: sideLength), count: sideLength)
        let cornerNode = nodes.first(where: { $0.connections.count == 2 })
        grid?[0][0] = cornerNode?.id ?? 0
        layout(startRow: 0, startCol: 0)
        
        print(nodes)
        if let grid {
            print(grid)
        }
    }
    
    private func partB() {
        
    }
    
    private func parse(input: String) -> Set<Node> {
        var nodes = Set<Node>()
        let lines = input.split(separator: "\n")
        
        for line in lines {
            let nodeLinkInfo = line.split(separator: "-")
            let links = nodeLinkInfo[1]
                .split(separator: ",")
                .compactMap { Int($0) }
            
            var node = Node(id: Int(String(nodeLinkInfo[0]))!, connections: Set(links))
            if let existingNode = nodes.first(where: { $0.id == node.id }) {
                node.connections = node.connections.union(existingNode.connections)
            }
            nodes.update(with: node)
            
            for link in links {
                if var existingNode = nodes.first(where: { $0.id == link }) {
                    existingNode.connections.insert(node.id)
                    nodes.update(with: existingNode)
                } else {
                    nodes.insert(Node(id: link, connections: [node.id]))
                }
            }
        }
        
        return nodes
    }
    
    private func layout(startRow: Int, startCol: Int) {
        guard var nodes, var grid else { return }
        
        for r in startRow..<grid.count {
            for c in startCol..<grid.count {
                let light = grid[r][c]
                if light != 0 {
                    if (r < grid.count - 1) && (grid[r + 1][c] == 0) {
                        if var node = nodes.first(where: { $0.connections.contains(light)} ) {
                            grid[r + 1][c] = node.id
                            node.connections.remove(light)
                            nodes.remove(node)
                            nodes.insert(node)
                            layout(startRow: r + 1, startCol: c)
                        }
                    }
                    if (c < grid.count - 1) && (grid[r][c + 1] == 0) {
                        if var node = nodes.first(where: { $0.connections.contains(light)} ) {
                            grid[r][c + 1] = node.id
                            node.connections.remove(light)
                            nodes.remove(node)
                            nodes.insert(node)
                            layout(startRow: r, startCol: c + 1)
                        }
                    }
                }
            }
        }
    }

}
