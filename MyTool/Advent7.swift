//
//  Advent7.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

struct Advent7 {
    
    let testInput =
    """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """
    
    enum Instruction: Hashable {
        case isAt(x: Int, y: Int)
        case isFrom(x: Int, y: Int, start: String)
        case isBetween(start: String, end: String)
    }
    
    typealias Definitions = [String: Set<Instruction>]

    func run() {
//        partA(input: advent7Input)
        partB(input: advent7Input)
    }
    
    private func partA(input: String) {
        let definitions = parse(input: input)
        if let coords = resolve(instructions: definitions["SHOVEL"]!, using: definitions) {
            print("7a: \(coords)")
        }
    }
    
    private func partB(input: String) {
        let definitions = parse(input: input)
        if let coords = resolve(instructions: definitions["PCR"]!, using: definitions) {
            print("7b: \(coords)")
        }
    }
    
    private func parse(input: String) -> Definitions {
        let lines = input.split(separator: "\n")
        
        var definitions = Definitions()
        for line in lines {
            if let match = line.firstMatch(of: /(\w+) is at (\d+),(\d+)/) {
                definitions[String(match.1), default: []].insert(.isAt(x: Int(match.2)!, y: Int(match.3)!))
            } else if let match = line.firstMatch(of: /(\w+) is ([+-])(\d+),([+-])(\d+) from (\w+)/) {
                var x = Int(match.3)!
                if match.2 == "-" { x = -x }
                var y = Int(match.5)!
                if match.4 == "-" { y = -y }
                definitions[String(match.1), default: []].insert(.isFrom(x: x, y: y, start: String(match.6)))
            } else if let match = line.firstMatch(of: /(\w+) is between (\w+) and (\w+)/) {
                definitions[String(match.1), default: []].insert(.isBetween(start: String(match.2), end: String(match.3)))
            }
        }
        return definitions
    }
    
    private func resolve(instructions: Set<Instruction>, using definitions: Definitions) -> (Int, Int)? {
        for instruction in instructions {
            switch instruction {
            case .isAt(x: let x, y: let y):
                return (x, y)
            case .isFrom(x: let x, y: let y, start: let start):
                guard let instructions = definitions[start] else { continue }
                
                let startCoords = resolve(instructions: instructions, using: definitions)
                guard let startCoords else { continue }
                return (startCoords.0 + x, startCoords.1 + y)
            case .isBetween(start: let start, end: let end):
                guard let startInstructions = definitions[start] else { continue }
                guard let endInstructions = definitions[end] else { continue }

                let startCoords = resolve(instructions: startInstructions, using: definitions)
                let endCoords = resolve(instructions: endInstructions, using: definitions)
                guard let startCoords, let endCoords else { continue }
                return ((startCoords.0 + endCoords.0) / 2, (startCoords.1 + endCoords.1) / 2)
            }
        }
        return nil
    }
}
