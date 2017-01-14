//
//  PlotTests.swift
//  SemiMarkov
//
//  Created by Andrew Hill on 1/14/17.
//  Copyright © 2017 Set. All rights reserved.
//

import XCTest
@testable import SemiMarkov

class PlotTests: XCTestCase {
  
  func testPlotSimulation() {
    let ac = MarkovSketch()
    let state_count = 5
    let ps = Events(state_count: state_count)
    
    for p in ps {
      ac.add(state: p.0, duration: Double(p.1))
    }
    
    for state in ac.states {
      print("From State: ", state.id[
        state.id.startIndex..<state.id.index(state.id.startIndex, offsetBy: 6)
      ])
      for (connection, trans) in zip(state.connections, state.transitions) {
        let midpoint_pdf = trans.midpoint_pdf()
        print("", "Edge to: ", connection [
          connection.startIndex..<connection.index(connection.startIndex, offsetBy: 6)
          ], trans.counter, midpoint_pdf)
      }
    }
  }
  
}
