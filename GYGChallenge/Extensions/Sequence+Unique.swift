//
//  Array+Unique.swift
//  GYGChallenge
//
//  Created by Joseph El Mallah on 28.10.2024.
//

import Foundation

extension Sequence where Element: Hashable {
    func uniqued() -> [Element] {
        var set = Set<Element>()
        return filter { set.insert($0).inserted }
    }
}

extension Array where Element: Hashable {
    mutating func appemtUnique(_ newElement: Element) {
        if !contains(newElement) {
            append(newElement)
        }
    }
    
    mutating func appenduniquely(contentOf elements: [Element]) {
        for element in elements {
            appemtUnique(element)
        }
    }
}
