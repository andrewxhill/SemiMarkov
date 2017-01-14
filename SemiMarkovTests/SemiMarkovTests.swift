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
    let ac = MarkovSketch()
    XCTAssert(ac.count < 1)
  }
  
  func testAdd() {
    let ac = MarkovSketch()
    let state_count = 10
    let ps = Events(state_count: state_count)
    for p in ps {
      ac.add(state: p.0, duration: Double(p.1))
    }
    XCTAssert(ac.transitionCount == ps.count - 1) // slices in a loaf
    XCTAssert(ac.npoints == ps.count) 
    XCTAssert(ac.states.count == state_count)
  }
  
}
