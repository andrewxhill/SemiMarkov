//
//  Utils.swift
//  SemiMarkovTests
//  A semi-Markov model with approximate durations.
//
//  Created by Andrew Hill on 1/13/17.
//  Copyright © 2017 Set. All rights reserved.
//
//  based off https://raw.githubusercontent.com/carsonfarmer/predicure/
//  Copyright © 2017 Carson J. Q. Farmer <carson@set.gl>
//  Some ideas borrowed from https://github.com/aijunbai/user-modelling
//  Copyright © 2015 Aijun Bai, Alibaba Inc.
//  All rights reserved. BSD-2 Licensed.
//

import XCTest
@testable import SemiMarkov


public func poissonRvs(lambda: Double) -> Double {
  var k = 0
  var prob = exp(-lambda)
  var cdf = prob
  let u = Double(Double(arc4random()) / Double(UINT32_MAX))
  while u > cdf {
    prob *= lambda / Double(k+1)
    cdf += prob
    k += 1
  }
  return Double(k)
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

func Transitions(stateCount: Int = 10) -> Array<(State, State, Double)> {
  // Return sequence of random 'transitions' with random 'holding times'.
  var ids = [String]()
  var states = [State]()
  var holds = [Double]()
  for _ in 0..<stateCount {
    let id = UUID().uuidString
    states.append( State(id: id) )
    ids.append(id)
    // Random holding times between 12 hours and 1 hour
    let t = 3600.0 + 3600 * 12 * (Double(arc4random()) / Double(UINT32_MAX))
    holds.append(t)
  }
  var total_time = 0.0
  var events = Array<(State, State, Double)>()
  var last_state = states[0]
  var uniqueStates = Set<String>()
  while total_time < 3600*72 || uniqueStates.count < states.count {  // 72 hours for now
    let i = Int(arc4random_uniform(UInt32(states.count)))
    let state = states[i]
    if state.id != last_state.id {
      // dwell time is technically wrong here, associted with current state not last state
      let dwell = poissonRvs(lambda: holds[i] / 3600.0)
      uniqueStates.insert(state.id)
      events.append((last_state, state, dwell))
      last_state = state
      total_time += dwell
    }
  }
  return events
}

