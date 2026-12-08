//
//  AdventTemplate.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

struct Advent2 {
    
    let colourMap: [Character: Int] = [
        "r": 0,
        "o": 1,
        "y": 2,
        "g": 3,
        "b": 4,
        "v": 5
    ]
    
    let program = "obbvb"
    
    func run() {
        partA(program: advent2Input)
        partB(program: advent2Input)
    }
    
    private func partA(program: String) {
        print("2a: \(distance(program: program))")
    }
    
    private func partB(program: String) {
        let maximised = String(program.sorted { a, b in
            var aVal = colourMap[a]!
            var bVal = colourMap[b]!
            if aVal == 0 { aVal = 6 }
            if bVal == 0 { bVal = 6 }
            return (aVal - bVal) > 0
        })
        print("2b: \(distance(program: maximised))")
    }
    
    private func distance(program: String) -> Int {
        var position: Character = "r"
        var totalDistance = 0
        for waypoint in program {
            var distance = colourMap[waypoint]! - colourMap[position]!
            if distance <= 0 { distance += colourMap.count }
            totalDistance += distance
            position = waypoint
        }
        return totalDistance
    }
}
