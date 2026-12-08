//
//  Utils.swift
//  MyTool
//
//  Created by James Weatherley on 08/12/2026.
//

import Foundation

struct Utils {
    static func permutationsWithRepetition<T>(buttons: [T], count: Int) -> [[T]] {
        guard count >= 0 else { return [] }

        var permutations: [[T]] = [[]]
        for _ in 0..<count {
            permutations = permutations.flatMap { prefix in
                buttons.map { prefix + [$0] }
            }
        }
        return permutations
    }
}
