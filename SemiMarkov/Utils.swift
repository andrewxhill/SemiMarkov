//
//  Utils.swift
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

public func linspace(start: Double, stop: Double, num: Int = 50) -> Array<Double> {
  /*
   Return evenly spaced numbers over a specified interval.
   
   Parameters
   ----------
   start : scalar
   The starting value of the sequence.
   end : scalar
   The end value of the sequence.
   num : int, optional
   Number of samples to generate. Default is 50. Must be non-negative.
   
   Notes
   -----
   Returns num evenly spaced samples, calculated over the interval
   [start, stop]. This is a pure python version of numpy's linspace to avoid
   a numpy depenency.
   */
  var values = Array<Double>()
  if num == 1 {
    values.append(stop)
    return values
  }
  let h = (stop - start) / Double(num)
  for i in 0..<num+1 {
    values.append(start + h * Double(i))
  }
  return values
}

public func smoothed(hist: StreamHist, x: Double, window: Bool) -> Double {
  /*
   Return mean probability over `window` centered at `x`.
   
   Parameters
   ----------
   x : scalar
   Location at which to estimate the (smoothed) PDF value.
   window : scalar
   Smoothing window, in minutes. If window is False, we
   return the 'unsmoothed' PDF value at x. If window is True or None,
   the standard deviation of durations is used as the window size.
  */
  if window == true {
    if let variance = hist.variance {
      let win = sqrt(variance)
      let W = linspace(start: x-win/2, stop: x+win/2, num: Int(win))
      var result = 0.0
      for i in W {
        result += hist.pdf(i)
      }
      return result / Double(W.count)
    }
  }
  return hist.pdf(x)
}


