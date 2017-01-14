//
//  Utils.swift
//  SemiMarkov
//
//  Created by Andrew Hill on 1/14/17.
//  Copyright © 2017 Set. All rights reserved.
//

import XCTest
@testable import SemiMarkov


public func poissonRvs(lambda: Double) -> Int {
  var k = 0
  var prob = exp(-lambda)
  var cdf = prob
  let u = Double(Double(arc4random()) / Double(UINT32_MAX))
  while u > cdf {
    prob *= lambda / Double(k+1)
    cdf += prob
    k += 1
  }
  return k
}

public func contains_same(s: Array<Double>, t: Array<Double>) -> Bool {
  let s = Set(s)
  let t = Set(t)
  return s.isSubset(of: t ) && t.isSubset(of: s)
}

public func all_close(s: Array<Double>, t: Array<Double>, tol: Double = 1e-8) -> Bool {
  // Ignores inf and nan values...
  for (a, b) in zip(s, t) {
    if abs(a - b) < tol && a < DBL_MAX && b < DBL_MAX {
      return false
    }
  }
  return true
}

func Events(state_count: Int = 10) -> Array<(State, Int)> {
  // Return sequence of random 'states' with random 'times'.
  var ids = [String]()
  var states = [State]()
  var holds = [Double]()
  for _ in 0..<state_count {
    let id = UUID().uuidString
    states.append(
      State(id: id)
    )
    ids.append(id)
    // Random holding times between 12 hours and 1 hour
    let t = 3600.0 + 3600 * 12 * (Double(arc4random()) / Double(UINT32_MAX))
    holds.append(t)
  }
  var total_time = 0
  var events = Array<(State, Int)>()
  var last_state_id = ""
  var uniqueStates = Set<String>()
  while total_time < 3600*72 || uniqueStates.count < states.count {  // 72 hours for now
    let i = Int(arc4random_uniform(UInt32(states.count)))
    let state = states[i]
    
    if state.id != last_state_id {
      uniqueStates.insert(state.id)
      last_state_id = state.id
      let dwell = poissonRvs(lambda: holds[i] / 3600.0) * 3600
      total_time += dwell
      events.append((state, dwell))
    }
  }
  return events
}
