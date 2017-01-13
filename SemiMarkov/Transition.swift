//
//  Transition.swift
//  SemiMarkov
//
//  Created by Andrew Hill on 1/13/17.
//  Copyright © 2017 Set. All rights reserved.
//

import Foundation
import StreamHist

public class Transition {
  var counter: Int = 0
  var holding: StreamHist = StreamHist()
  
  public func add( other: Transition ) {
    self.counter += other.counter
    self.holding.merge(other.holding)
  }
  
  public func update( duration: Double, count: Int ) {
    self.counter += count
    self.holding.update(n: duration)
  }
  
  public func update( duration: StreamHist) {
    self.holding.merge(duration)
  }
  
  public func duration_density( x: Double ) -> Double {
    return smoothed(hist: self.holding, x: x, window: false)  // window? defaults to std dev
  }
  
}
