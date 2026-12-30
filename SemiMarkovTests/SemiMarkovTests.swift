//
//  SemiMarkovTests.swift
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

class SemiMarkovTests: XCTestCase {
  
  func testInit() {
    // Basic (empty) model tests
    let ac = SemiMarkov()
    XCTAssert(ac.states.count < 1, "Incorrect initial set of states")
    XCTAssert(ac.transitionCount < 1, "Incorrect initial transition count")
    XCTAssert(ac.stateCount < 1, "Incorrect initial state count")
  }
 
  func testUpdate() {
    // Just make sure aggregate numbers are right after updating
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    for p in ps {
      ac.update(i: p.0, j: p.1, duration: p.2)
    }
    // slices in a loaf
    XCTAssert(ac.transitionCount == ps.count, "Incorrect transition count")
    XCTAssert(ac.stateCount == stateCount, "Incorrect state count")
  }

  func testBatch() {
    // Compares batch inputs to discrete updates; almost not needed...
    let update = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    for p in ps {
      update.update(i: p.0, j: p.1, duration: p.2)
    }
    let batch = SemiMarkov()
    batch.batch(transitions: ps)
    XCTAssert(update.states == batch.states, "Inconsistent state sets")
    XCTAssert(update.stateCount == batch.stateCount, "Inconsistent state count")
    XCTAssert(update.transitionCount == batch.transitionCount,
              "Inconsistent transition count")
  }
  
  func testContains() {
    // Tests that both starting and ending states are contained in the model
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    ac.batch(transitions: ps)
    var unique = Array(Set(ps.map({$0.0})))
    for u in unique {
      XCTAssert(ac.contains(u), "State count error: " + u.id)
    }
    unique = Array(Set(ps.map({$0.1})))
    for u in unique {
      XCTAssert(ac.contains(u), "State count error: " + u.id)
    }
  }
  
  func testVisitationCount() {
    // Effectively also tests visitationFrom and visitationTo private methods
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    ac.batch(transitions: ps)
    let unique = Array(Set(ps.map({$0.0})))
    for u in unique {
      let count = ps.filter({$0.0 == u || $0.1 == u}).count
      let test = ac.visitationCount(state: u)
      XCTAssert(test == count,
                "Visitation count error: " + String(test) + " " + String(count))
    }
  }
  
//  func testVisitationFrom() {
//    // testVisitationCount test pretty much already covers this...
//    let ac = SemiMarkov()
//    let stateCount = 10
//    let ps = Transitions(stateCount: stateCount)
//    ac.batch(transitions: ps)
//    let unique = Array(Set(ps.map({$0.0})))
//    for u in unique {
//      let count = ps.filter({$0.0 == u}).count
//      let test = ac.visitationFrom(state: u)
//      XCTAssert(test == count, "Visitation count error: " + u.id)
//    }
//  }

//  func testVisitationTo() {
//    // testVisitationCount test pretty much already covers this...
//    let ac = SemiMarkov()
//    let stateCount = 10
//    let ps = Transitions(stateCount: stateCount)
//    ac.batch(transitions: ps)
//    let unique = Array(Set(ps.map({$0.0})))
//    for u in unique {
//      let count = ps.filter({$0.1 == u}).count
//      let test = ac.visitationTo(state: u)
//      XCTAssert(test == count, "Visitation count error: " + u.id)
//    }
//  }
  
  func testTransitionCount() {
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    ac.batch(transitions: ps)
    let unique = Array(Set(ps.map({$0.0})))
    for u in unique {
      for z in unique {
        if u != z {
          let count = ps.filter({$0.0 == u && $0.1 == z}).count
          let test = ac.transitionCount(i: u, j: z)
          XCTAssert(test == count,
                    "Transition count error: " + u.id + "->" + z.id)
        }
      }
    }
  }
  
  func testTransitionProbabilities() {
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    ac.batch(transitions: ps)
    let unique = Array(Set(ps.map({$0.0})))
    for u in unique {
      for z in unique {
        let one = ps.filter({$0.0 == u && $0.1 == z}).count
        let two = ps.filter({$0.0 == u}).count
        let prob = Double(one)/Double(two)
        let test = ac.transitionProbability(i: u, j: z)
        XCTAssert(abs(test - prob) < 0.02, // Is this good enough?
                  "Transition probability error: " + u.id + " -> " + z.id)
      }
    }
  }
  
  func testQuery() {
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    ac.batch(transitions: ps)
    let unique = Array(Set(ps.map({$0.0})))
    for u in unique {
      for z in unique {
        if u != z {
          let one = ps.filter({$0.0 == u && $0.1 == z})
          let two = ps.filter({$0.0 == u})
          var prob = Double(one.count)/Double(two.count)
          var test = ac.query(paths: Array([(u, z, 0.0)]), useDuration: false)
          XCTAssert(abs(test[0].3 - prob) < 0.02, // Is this good enough?
            "Query error: " + u.id + " -> " + z.id)
          // Test with duration
          let dur = one.reduce(0.0, {$0 + $1.2})/Double(one.count)
          let blah = ((exp(-dur) * pow(dur, Double(dur))) / tgamma(Double(dur) + 1))
          prob *= blah
          test = ac.query(paths: Array([(u, z, dur)]), useDuration: true)
          XCTAssert(abs(test[0].3 - prob) < 0.01, // Is this good enough?
            "Query error: " + String(prob) + " -> " + String(test[0].3))
        }
      }
    }
  }

  func testDirection() {
    // Moves are one-way here, so a model that mixes up from and to fails
    let ac = SemiMarkov()
    let home = State(id: "home")
    let work = State(id: "work")
    let gym = State(id: "gym")
    ac.batch(transitions: [(home, work, 1.0), (work, home, 9.0),
                           (home, work, 1.0), (work, gym, 9.0),
                           (gym, home, 2.0), (home, work, 1.0),
                           (work, home, 9.0)])
    XCTAssert(ac.transitionCount(i: work, j: gym) == 1)
    XCTAssert(ac.transitionCount(i: gym, j: work) == 0)
    XCTAssert(abs(ac.transitionProbability(i: home, j: work) - 1.0) < 1e-6)
    XCTAssert(abs(ac.transitionProbability(i: work, j: home) - 2.0/3.0) < 1e-6)
    XCTAssert(abs(ac.transitionProbability(i: work, j: gym) - 1.0/3.0) < 1e-6)
    XCTAssert(ac.transitionProbability(i: gym, j: work) <= 1e-6)
  }
}
