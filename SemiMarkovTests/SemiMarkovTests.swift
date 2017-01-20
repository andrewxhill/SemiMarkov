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
    XCTAssert(ac.stateCount < 1)
  }
  
  func testAdd() {
    let ac = SemiMarkov()
    let stateCount = 10
    let ps = Transitions(stateCount: stateCount)
    for p in ps {
      ac.update(i: p.0, j: p.1, duration: p.2)
    }
    XCTAssert(ac.transitionCount == ps.count) // slices in a loaf
    XCTAssert(ac.stateCount == stateCount)
  }
  
}
