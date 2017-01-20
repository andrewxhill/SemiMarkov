//
//  SemiMarkovTests.swift
//  SemiMarkovTests
//
//  Created by Andrew Hill on 1/13/17.
//  Copyright © 2017 Set. All rights reserved.
//

import XCTest
@testable import SemiMarkov

class SemiMarkovTests: XCTestCase {
  
  func testInit() {
    let ac = SemiMarkov()
    XCTAssert(ac.count < 1)
  }
  
  func testAdd() {
    let ac = SemiMarkov()
    let state_count = 10
    let ps = Transitions(state_count: state_count)
    for p in ps {
      ac.update(i: p.0, j: p.1, duration: p.2)
    }
    XCTAssert(ac.transitionCount == ps.count) // slices in a loaf
    XCTAssert(ac.npoints == ps.count) 
    XCTAssert(ac.states.count == state_count)
  }
  
}
