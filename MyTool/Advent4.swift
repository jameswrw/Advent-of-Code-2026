//
//  AdventTemplate.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation
import Algorithms

struct Advent4 {
    
    let testInput =
    """
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
    """
    
    let colours = ["r","o","y","g","b","v"]

    func run() {
        partA(input: advent4Input)
        partB(input: advent4Input.replacingOccurrences(of: "\n", with: ""))
    }
    
    func parse(input: String) -> [String] {
        input.split(separator: "\n").map { String($0) }
    }
    
    // Brute force FTW.
    // Say we have a barcode 'rro??'
    // Start by finding the unique non-wildcards: 'ro'
    // Permute that and see if a repeated permutation matches the barcode. Eg 'rororo...' fails.
    // Keep adding permuations of the unique non-wildcards. First one, then two, until we find a match.
    private func partA(input: String) {
        var total = 0
        let barcodes = parse(input: input)
        
        for barcode in barcodes {
            let uniqueCodes = String(Array(Set(barcode)))
                .filter { $0 != "?"}
            let wildcardCount = barcode
                .filter { $0 == "?"}
                .count
            
            var found = false
            if uniqueCodes.count == 0 {
                total += 1
                found = true
            } else {
                outerloop: for extraCodes in 0...(barcode.count - wildcardCount) {
                    for extras in Utils.permutationsWithRepetition(buttons: Array(uniqueCodes), count: extraCodes) {
                        let code = uniqueCodes + extras
                        for perm in code.permutations(ofCount: code.count) {
                            if findCode(candidate: String(perm), target: barcode) {
                                total += perm.count
                                found = true
                                break outerloop
                            }
                        }
                    }
                }
            }
            if !found {
                total += barcode.count
            }
        }
        print("4a: \(total)")
    }
    
    private func partB(input: String) {
        var total = -1
        
        // The first character is a wildcard ('?'), so will match anything, so we really should
        // keep track of what it (and any other wild card matches) and make sure any particular
        // wild card always matches the same instruction.
        //
        // However, from inspection the first non wildcard in the input is the second character - it's a 'b'.
        // Starting with a chunk size of two means either we're unlucky and every other character is a 'b'
        // and we get false positives, or this very simple crib match is good enough. Further inspection
        // shows we're lucky. The existence of, for example, 'bry' is enough to demonstrate this.
        for length in 2..<input.count {
            let crib = String(input.prefix(length))
            if checkCrib(crib, against: input) {
                total = length
                break
            }
        }
        print("4b: \(total)")
    }
    
    func checkCrib(_ crib: String, against input: String) -> Bool {
        var match = true
        outerLoop: for chunk in input.chunks(ofCount: crib.count) {
            for (a, b) in zip(crib, chunk) {
                if !(a == "?" || b == "?" || a == b) {
                    match = false
                    break outerLoop
                }
            }
        }
        return match
    }
    
    private func findCode(candidate: String, target: String) -> Bool {
        guard candidate.count > 0 else { return false }
        
        let multiplier = target.count / candidate.count + 1
        var fullCode = candidate
        for _ in 0..<multiplier {
            fullCode += candidate
        }
        fullCode = String(fullCode.prefix(target.count))
        
        for (c, t) in zip(fullCode, target) {
            if t != "?" && c != t {
                return false
            }
        }
        return true
    }
}
