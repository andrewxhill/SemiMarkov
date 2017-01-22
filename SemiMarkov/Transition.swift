//
//  Transition.swift
//  SemiMarkov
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

import Foundation
import StreamHist

/// A single 'transition' in a semi-Markov model.
public class Transition {
  
  /// The total number of times this Transition has occured.
  var counter: Int = 0
  /// The histogram of holding times before entering this state transition
  var holding: StreamHist = StreamHist()
  
  /**
  Merge another Transition into this one.
   
  - Parameters:
    - other: The other Transition to merge into this one.
  */
  public func merge( other: Transition ) {
    counter += other.counter
    holding.merge(other.holding)
  }
  
  /**
  Update the count and holding time distribution of this Transition.
  
  - Parameters:
    - duration: A duration to add to the underlying holding time distribution.
    - count: Additional transition count to add to the current count.
  */
  public func update( duration: Double, count: Int = 1 ) {
    counter += count
    holding.update(n: duration)
  }
  
  /**
  Update the holding time distribution of this Transition.
   
  - Parameters:
    - duration: A holding time distribution to merge into this Transition.
  */
  public func update( duration: StreamHist ) {
    holding.merge(duration)
  }
  
  /**
  Estimate a probability density value for a given duration.
   
  - Parameters:
    - d: The duration for which to estimate a probability density value.
   
  - Returns: A probability density estimate from the duration distribution.
  */
  public func durationDensity( _ d: Double ) -> Double {
    // TODO: What is a good window size? Defaults to std dev in smoothed...
    return smoothed(hist: holding, x: d, window: false)
  }

}
