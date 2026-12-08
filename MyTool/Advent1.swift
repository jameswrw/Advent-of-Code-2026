//
//  Advent1.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

class Advent1 {
    let testInput = [
        57,57,55,57,76,
        78,57,45,43,78,
        43,76,43,78,57,
        45,57,76,43,43,
        76
    ]
    var puzzleInput = [Int]()
    
    func run() {
        let input = parse()
        partA(input: input)
        partB(input: input)
    }
    
    func parse() -> [Int] {
        advent1Input
            .split(separator: "\n")
            .compactMap { Int($0) }
    }
    
    private func partA(input: [Int]) {
        var dict = [Int: Int]()
        for i in input {
            dict[i] = (dict[i] ?? 0) + 1
        }
        let result =
        dict
            .sorted(by: {$0.value < $1.value})
            .suffix(3)
            .map { $0.0 }
            .reduce(1, *)
        
        print("1a: \(result)")
    }
    
    private func partB(input: [Int]) {
        var dict = [Int: Int]()
        for i in input {
            dict[i] = (dict[i] ?? 0) + 1
        }
        let result =
        dict
            .sorted(by: {$0.value < $1.value})
            .prefix(3)
            .map { $0.0 }
            .reduce(1, *)
        
        print("1b: \(result)")
    }
}
