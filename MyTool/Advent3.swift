//
//  AdventTemplate.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation

struct Advent3 {
    
    let testForest =
    """
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """
    
    func run() {
        let forest = parse(input: advent3Input)
        partA(forest: forest)
        partB(forest: forest)
    }
    
    private func partA(forest: [[Character]]) {
        var squares = 0
        for (r, row) in forest.enumerated() {
            for (c, col) in row.enumerated() {
                if col == "#" {
                    squares += findSquares(row: r, col: c, forest: forest)
                }
            }
        }
        print("3a: \(squares)")
    }
    
    private func partB(forest: [[Character]]) {
        var squares = 0
        for (r, row) in forest.enumerated() {
            for (c, col) in row.enumerated() {
                if col == "#" {
                    squares += findRotatedSquares(row: r, col: c, forest: forest)
                }
            }
        }
        print("3b: \(squares)")
    }
    
    private func parse(input: String) -> [[Character]] {
        input
            .split(separator: "\n")
            .map { Array($0) }
    }
    
    func findSquares(row: Int, col: Int, forest: [[Character]]) -> Int {
        var squares = 0
        var candiateLengths = [Int]()
        for x in (col + 1)..<forest[0].count {
            if forest[row][x] == "#" {
                candiateLengths.append(x - col)
            }
        }
        for candiateLength in candiateLengths {
            if row + candiateLength < forest.count && forest[row + candiateLength][col] == "#" {
                if forest[row + candiateLength][col + candiateLength] == "#" {
                    squares += 1
                }
            }
        }
        return squares
    }
    
    func findRotatedSquares(row: Int, col: Int, forest: [[Character]]) -> Int {
        var squares = 0
        var candiateSides = [(dx: Int, dy: Int)]()
        for r in row..<forest.count {
            for c in (col + 1)..<forest[0].count {
                if forest[r][c] == "#" {
                    candiateSides.append((dx: c - col, dy: r - row))
                }
            }
        }
        for candiateSide in candiateSides {
            let x2 = col - candiateSide.dy
            let y2 = row + candiateSide.dx
            let x3 = x2 + candiateSide.dx
            let y3 = y2 + candiateSide.dy
            
            if (x2 >= 0) && (y2 < forest.count) && (y3 < forest[0].count) {
                if forest[y2][x2] == "#" && forest[y3][x3] == "#" {
                    squares += 1
                }
            }
        }
        return squares
    }
}
