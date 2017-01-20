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
    let ac = SemiMarkov()
    XCTAssert(ac.states.count < 1)
    XCTAssert(ac.transitionCount < 1)
    XCTAssert(ac.stateCount < 1)
  }
 
  func testUpdate() {
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    for p in ps {
      ac.update(i: p.0, j: p.1, duration: p.2)
    }
    XCTAssert(ac.transitionCount == ps.count) // slices in a loaf
    XCTAssert(ac.stateCount == stateCount)
  }

  func testBatch() {
    let update = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    for p in ps {
      update.update(i: p.0, j: p.1, duration: p.2)
    }
    let batch = SemiMarkov()
    batch.batch(transitions: ps)
    XCTAssert(update.states == batch.states)
    XCTAssert(update.stateCount == batch.stateCount)
    XCTAssert(update.transitionCount == batch.transitionCount)
  }
}
