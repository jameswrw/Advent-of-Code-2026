//
//  Advent8.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

struct Advent8 {
    
    struct PasswordParameters {
        let seed: String
        let start: Int
        let length: Int
    }
    
    let testInput =
    """
    Seed: abcde
    Password start: 60
    Password length: 100000000000008
    """
    
    func run() {
        partA(input: advent8Input)
        partB(input: testInput)
    }
    
    private func partA(input: String) {
        if let parameters = parse(input: input) {
            let password = buildPassword(parameters: parameters)
            print("8a: \(password)")
        }
    }
    
    private func partB(input: String) {
        if let parameters = parse(input: input) {
            let password = buildPassword(parameters: parameters)
            print("8b: \(password)")
        }
    }
    
    func parse(input: String) -> PasswordParameters? {
        let lines = input.split(separator: "\n")
            .map { String($0) }
        
        let seedMatch = lines[0].firstMatch(of: /Seed: (\w+)/)
        let startMatch = lines[1].firstMatch(of: /Password start: (\d+)/)
        let lengthMatch = lines[2].firstMatch(of: /Password length: (\d+)/)
        guard let seedMatch, let startMatch, let lengthMatch else { return nil }
        
        return PasswordParameters(seed: String(seedMatch.1), start: Int(String(startMatch.1))!, length: Int(String(lengthMatch.1))!)
    }

    func buildPassword(parameters: PasswordParameters, depth: Int = 0) -> String {
        let seed = parameters.seed
        while seed.count < parameters.start + parameters.length {
            let startIndex = seed.index(seed.startIndex, offsetBy: depth)
            let endIndex  = seed.index(startIndex, offsetBy: depth + 1)
            let substring = seed[startIndex..<endIndex].reversed()
            return buildPassword(
                parameters: PasswordParameters(
                    seed: seed + substring,
                    start: parameters.start,
                    length: parameters.length
                ),
                depth: depth + 1
            )
        }
        
        let passwordStartIndex = seed.index(seed.startIndex, offsetBy: parameters.start - 1)
        let passwordEndIndex = seed.index(passwordStartIndex, offsetBy: parameters.length)
        return String(seed[passwordStartIndex..<passwordEndIndex])
    }
}
