//
//  Advent7.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

class Advent7 {
    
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
    var definitions = Definitions()

    func run() {
        partA(input: advent7Input)
        partB(input: advent7Input)
        print("Done")
    }
    
    private func partA(input: String) {
        definitions = parse(input: input)
        if let coords = resolve(instructions: definitions["SHOVEL"]!) {
            print("7a: \(coords)")
        }
    }
    
    private func partB(input: String) {
        let equations = makeEquations(from: parse(input: input))
        guard let coordinates = solve(equations: equations, for: "X") else {
            print("7b: Unable to resolve X")
            return
        }
        print("7b: \(formatCoordinate(coordinates.0)),\(formatCoordinate(coordinates.1))")
    }

    private struct Equation {
        var coefficients: [String: Double]
        var x: Double
        var y: Double
    }

    private func makeEquations(from definitions: Definitions) -> [Equation] {
        var equations: [Equation] = []

        for (location, instructions) in definitions {
            for instruction in instructions {
                var coefficients = [location: 1.0]
                var x = 0.0
                var y = 0.0

                switch instruction {
                case .isAt(let atX, let atY):
                    x = Double(atX)
                    y = Double(atY)
                case .isFrom(let dx, let dy, let start):
                    coefficients[start, default: 0] -= 1
                    x = Double(dx)
                    y = Double(dy)
                case .isBetween(let start, let end):
                    coefficients[location] = 2
                    coefficients[start, default: 0] -= 1
                    coefficients[end, default: 0] -= 1
                }
                coefficients = coefficients.filter { $0.value != 0 }
                equations.append(Equation(coefficients: coefficients, x: x, y: y))
            }
        }
        return equations
    }

    private func solve(equations: [Equation], for target: String) -> (Double, Double)? {
        // Place the target last so elimination can determine it even when other
        // locations remain underdetermined.
        let locations = Set(equations.flatMap { $0.coefficients.keys })
        guard locations.contains(target) else { return nil }
        let ordered = locations.filter { $0 != target }.sorted() + [target]
        let indices = Dictionary(uniqueKeysWithValues: ordered.enumerated().map { ($1, $0) })
        let tolerance = 1e-9

        struct Row {
            var coefficients: [Int: Double]
            var x: Double
            var y: Double
        }

        var pivots: [Int: Row] = [:]
        for equation in equations {
            var row = Row(
                coefficients: Dictionary(uniqueKeysWithValues: equation.coefficients.map {
                    (indices[$0.key]!, $0.value)
                }),
                x: equation.x,
                y: equation.y
            )

            while let pivot = row.coefficients.keys.min() {
                guard let factor = row.coefficients[pivot] else { break }
                if let existing = pivots[pivot] {
                    for (index, value) in existing.coefficients {
                        let updated = row.coefficients[index, default: 0] - factor * value
                        row.coefficients[index] = abs(updated) < tolerance ? nil : updated
                    }
                    row.x -= factor * existing.x
                    row.y -= factor * existing.y
                } else {
                    for (index, value) in row.coefficients {
                        row.coefficients[index] = value / factor
                    }
                    row.x /= factor
                    row.y /= factor
                    pivots[pivot] = row
                    break
                }
            }
        }

        guard let result = pivots[ordered.count - 1] else { return nil }
        return (result.x, result.y)
    }

    private func formatCoordinate(_ value: Double) -> String {
        let rounded = value.rounded()
        return abs(value - rounded) < 1e-7 ? String(format: "%.0f", rounded) : String(value)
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
    
    private func resolve(instructions: Set<Instruction>) -> (Int, Int)? {
        for instruction in instructions {
            switch instruction {
            case .isAt(x: let x, y: let y):
                return (x, y)
            case .isFrom(x: let x, y: let y, start: let start):
                guard let instructions = definitions[start] else { continue }
                
                let startCoords = resolve(instructions: instructions)
                guard let startCoords else { continue }
                return (startCoords.0 + x, startCoords.1 + y)
            case .isBetween(start: let start, end: let end):
                guard let startInstructions = definitions[start] else { continue }
                guard let endInstructions = definitions[end] else { continue }

                let startCoords = resolve(instructions: startInstructions)
                let endCoords = resolve(instructions: endInstructions)
                guard let startCoords, let endCoords else { continue }
                return ((startCoords.0 + endCoords.0) / 2, (startCoords.1 + endCoords.1) / 2)
            }
        }
        return nil
    }
    
}
