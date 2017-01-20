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
  
  public func duration_density( _ x: Double ) -> Double {
    // TODO: What is a good window size? Defaults to std dev in smoothed...
    return smoothed(hist: self.holding, x: x, window: false)
  }
  
  public func midpoint_pdf() -> Double {
    let mx = self.holding._max
    let mn = self.holding._min
    let mp = mn + (mx - mn) / 2
    return self.holding.pdf(mp)
  }
  
}
