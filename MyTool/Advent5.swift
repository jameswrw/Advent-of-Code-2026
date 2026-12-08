//
//  AdventTemplate.swift
//  MyTool
//
//  Created by James Weatherley on 04/12/2026.
//

import Foundation
import Algorithms

struct Advent5 {
    
    let testInput = "[9] [*9] [/2] [1->9] [oct] [bksp]"
    
    func run() {
        partA(input: advent5Input)
        partB(input: advent5Input)
    }
    
    private func partA(input: String) {
        let buttons = parse(input: input)
        var buttonPerms = [[String]]()
        
        for x in 1...3 {
            buttonPerms += Utils.permutationsWithRepetition(buttons: buttons, count: x)
        }
       
        var obtainableNumbers = Set<Int>()
        for perm in buttonPerms {
            let result = performButtonPresses(buttons: perm)
            obtainableNumbers.insert(result)
        }
        print("5a: \(obtainableNumbers.reduce(0, +))")
    }
    
    private func partB(input: String) {
        
        // Start by storing zero
        //   Press all buttons in input on each value in stored results
        //   Store new results
        //   Repeat while store is still growing
        
        let buttons = parse(input: input)
        var obtainableNumbers: Set<String> = ["0"]
        var previousCount = 1
        
        while true {
            for initialValue in obtainableNumbers {
                for button in buttons {
                    let result = performButtonPresses(buttons: [String(button)], initialValue: initialValue)
                    obtainableNumbers.insert(String(result))
                }
            }
            if obtainableNumbers.count == previousCount {
                break
            } else {
                previousCount = obtainableNumbers.count
            }
        }
        
        let result = obtainableNumbers
            .compactMap { Int($0) }
            .reduce(0, +)
        print("5b: \(result)")
    }
    
    private func parse(input: String) -> [String] {
        input.split(separator: " ")
            .map { String($0) }
    }
    
    private func performButtonPresses(buttons: [String], initialValue: String = "0") -> Int {
        var display = initialValue
        var mutableButtons = buttons
        
        let oldDisplay = display
        while mutableButtons.count > 0 {
            let button =  mutableButtons.removeFirst()
            
            if let match = button.firstMatch(of: /\[(\d+)\]/) { // [A]
                if display == "0" {
                    display = String(match.1)
                } else {
                    display.append(String(match.1))
                }
            } else if let match = button.firstMatch(of: /\[\*(\d+)\]/) { // [*A]
                display = String(Int(display)! * Int(match.1)!)
            } else if let match = button.firstMatch(of: /\[\/(\d+)\]/) { // [/A]
                display = String(Int(display)! / Int(match.1)!)
            } else if let match = button.firstMatch(of: /\[(\d+)->(\d+)\]/) { // [A->B]
                display = display.replacingOccurrences(of: match.1, with: match.2)
            } else if let _ = button.firstMatch(of: /\[oct\]/) { // [oct]
                display = String(Int(display)!, radix: 8)
            } else if let _ = button.firstMatch(of: /\[bksp\]/) { // [bksp]
                display.removeLast()
                if display.isEmpty {
                    display = "0"
                }
            }
        }

        if display.count > 4 {
            display = oldDisplay
        }
        
        return Int(display)!
    }
}
