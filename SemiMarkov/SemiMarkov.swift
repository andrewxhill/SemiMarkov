//
//  SemiMarkov.swift
//  SemiMarkov
//  A sketch-based semi-Markov learner with approximate duration estimation.
//
//  Created by Andrew Hill on 1/13/17.
//  Copyright © 2017 Set. All rights reserved.
//
//  based off https://raw.githubusercontent.com/carsonfarmer/predicure/
//  Copyright © 2017 Carson J. Q. Farmer <carson@set.gl>
//  Some ideas borrowed from https://github.com/aijunbai/user-modelling
//  Copyright © 2015 Aijun Bai, Alibaba Inc.
//  All rights reserved. BSD-2 Licensed.


import Foundation
import StreamHist

public class SemiMarkov {
  
  public var transitionStates = Array<State>()
  public var density: Bool = false
  
  public func add( i: State, j: State, duration: Double, count: Int = 1) {
    i.add(state: j, duration: duration, count: count)
    self.transitionStates.append(i)
  }
  
  public func update( i: State, j: State, duration: Double, count: Int = 1) {
    i.update(state: j, duration: duration, count: count)
  }
  
  public func contains ( _ state: State ) -> Bool {
    // Test if a given state is in the sketch.
    if self.transitionStates.filter({$0 == state}).count > 0 {
      return true
    }
    return false
  }
  
  
  public func query( paths: Array<(State, State, Double)>, use_duration: Bool)  -> Array<(State, State, Double, Double, Double)> {
    /*
      Return query result of path.
      Parameters
      ----------
      path: tuple
      Path of state transitions (state_i, state_j, duration)
      use_duration: boolean
      Whether use duration or not
      Returns
      -------
      result: tuple
      Contains the join probability of all paths (multiple paths lead to
      multiplied probabilities) and each individual path component
      probability: (joint_probability, [(transition: probability), ...])
    */
    
    var probs = Array<Double>()
    for (s1, s2, d) in paths {
      var prob = self.transition_probability(i: s1, j: s2)
      if use_duration {
        prob *= self.duration_density(i: s1, j: s2, x: d)
        probs.append(prob)
      }
    }
    let joint_probability = probs.reduce(1.0,{$0 + $1})
    var results = Array<(State, State, Double, Double, Double)>()
    for ((s1, s2, d), prob) in zip(paths, probs) {
      results.append((s1, s2, d, prob, joint_probability))
    }
    return results
  }
  
  public var states: Array<State> {
    /*
     Current set of all possible states.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
     2. In python, this property should be computed via list comprehensions.
    */
    var ret = Array<State>()
    for s1 in self.transitionStates {
      if ret.filter({$0 == s1}).count == 0 {
        ret.append(s1)
      }
      for s2 in s1.connections {
        if ret.filter({$0 == s2}).count == 0 {
          ret.append(s2)
        }
      }
    }
    return ret
  }
  
  public func merge( other: SemiMarkov ) {
    /*
     Merge this model with other.
     
     Notes
     -----
     1. If memoizing return results, this would have to reset the caches.
    */
    for s1 in other.transitionStates {
      if self.contains(s1) {
        self.transitionStates.append(s1)
      } else {
        let target = self.transitionStates.filter({$0.id == s1.id})[0]
        for s2 in s1.connections {
          if let idx = s1.transitionMap[s2.id] {
            target.merge(state: s2, transition: s1.transitions[idx]  )
          }
        }
      }
    }
  }
  
  public func visitation_count( state: State ) -> Int {
    /*
     Visitation count from and to state.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    return self.visitation_from(state: state) + self.visitation_to(state: state)
    
  }
  
  public func visitation_from( state: State ) -> Int {
    /*
     Visitation count from state.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    var result = 0
    for s in self.states {
      result += self.transition_count(i: state, j: s)
    }
    return result
  }
  
  public func visitation_to( state: State ) -> Int {
    /*
     Visitation count to state.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    var result = 0
    for s in self.states {
      result += self.transition_count(i: s, j: state)
    }
    return result
  }
  
  func transition_count( i: State, j: State ) -> Int {
    /*
     Transition count from state1 to state2.'
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    if self.contains(i) {
      if i.contains(j) {
        return i.counter(state: j)
      }
    }
    return 0
  }
  
  public func transition_probability( i: State, j: State) -> Double {
    /*
     Transition probability from state1 to state2.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    var prob = 0.0
    if self.contains(i) {
      if i.contains(j) {
        prob = Double(i.counter(state: j)) / Double(self.visitation_from(state: i))
      }
    }
    return max(prob, 1e-6)
  }
  /*
  public func duration( i: State, j: State ) -> Array<Double> {
    /*
     Duration array from state1 to state2.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
    */
    
    if self.contains(i) {
      if i.contains(j) {
        return i.holding(state: j)
      }
    }
    
    return []
    
  }
  */
  
  func duration_density( i: State, j: State, x: Double) -> Double {
    /*
     Probability of waiting at state i for time t before transition to j.
     
     Notes
     -----
     1. This property could be memoized to speed calculations.
     2. This value could be smoothed to account for uncertainty in times.
    */
    
    var prob = 0.0
    if self.contains(i) {
      if i.contains(j) {
        prob = i.duration_density(state: j, x: x)
      }
    }
    return max(prob, 1e-6)
  }
 
  func _remove_state( remove: State ) {
    // Remove the given state from the model, ajusting counts accordingly.
    if self.contains(remove) {
      
      var trans_to = [String: Int]()
      var trans_from = [String: Int]()
      
      var total = 0
      for state in self.transitionStates {
        if state != remove {
          let tto = self.transition_count(i: state, j: remove)
          total += tto
          trans_to[state.id] = tto
          trans_from[state.id] = self.transition_count(i: remove, j: state)
        }
      }
      
      if total > 0 {
        for s1 in self.transitionStates {
          for s2 in s1.connections {
            if s1 != remove && s2 != remove {
              let count = trans_from[s1.id]! * trans_to[s2.id]! / total
              // TODO: update durations/holding times?
              s1.counterAdd(state: s2, count: count)
            }
          }
        }
      }
      self._discard_state(discard: remove)
    }
  }
  
  func _remove_all( removes: Array<State> ) {
    //'''Remove states from the resulting model.'''
    for s in removes {
      self._remove_state(remove: s)
    }
  }
  
  func _discard_transition( i: State, j: State ) {
    if self.contains(i) {
      i.remove(remove: j)
    }
  }
  
  func _discard_state( discard: State) {
    for s in self.transitionStates {
      self._discard_transition(i: discard, j: s)
      self._discard_transition(i: s, j: discard)
    }
  }
  func clean( topn: Int = 0, least: Int = 0) {
    /*
     Clean model by removing unlikely transitions and infrequent states.
     
     Parameters
     ----------
     topn : int
     If topn is not None, then only keep the topn states in terms
     of total visitation count.
     least : int
     If least is not None, then only keep the states with a total
     visitation count above least.
    */
    for s1 in self.transitionStates {
      for s2 in s1.connections {
        if self.transition_probability(i: s1, j: s2) <= 1e-6 {
          self._discard_transition(i: s1, j: s2)
        }
      }
    }
    var frequent = self.transitionStates
    if least > 0 {
      frequent = frequent.filter{ self.visitation_count(state: $0) > least}
    }
    if topn > 0 {
      frequent = frequent.sorted{ return self.visitation_count(state: $0) < self.visitation_count(state: $1) }
      var limited = Array<State>()
      var ct = 0
      while ct < min(frequent.count, topn) {
        limited.append(frequent[ct])
        ct += 1
      }
      frequent = limited
    }
    
    let removes = self.transitionStates.filter{ state in
      frequent.filter({$0 == state }).count == 0
    }
    
    self._remove_all(removes: removes)
    /*# TODO: May be sufficient to simply 'discard' states instead of
     # 'safely' removing them? Discarding throws away data... but probably
     # not worth the effort of a) maintaining removal code, and b) overhead
     # of removing things nicely?*/
  }
}









        
