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
  
  //  public var transitionStates = Array<State>()
  public var states = Set<State>()
//  public var density: Bool = false
  public var npoints: Int = 0
  
  public var count: Int {
    return self.states.count
  }
  
  public var transitionCount: Int {
    var transitions = 0
    for state in self.states {
      for transition in state.transitions {
        transitions += transition.counter
      }
    }
    return transitions
  }
  
  //  public var states: Array<State> {
  /*
   Current set of all possible states.
   
   Notes
   -----
   1. This property could be memoized to speed calculations.
   2. In python, this property should be computed via list comprehensions.
   */
  //    var ret = Array<State>()
  //    for s1 in self.transitionStates {
  //      if ret.filter({$0 == s1}).count == 0 {
  //        ret.append(s1)
  //      }
  //      for s2 in s1.connections {
  //        if ret.filter({$0 == s2}).count == 0 {
  //          ret.append(s2)
  //        }
  //      }
  //    }
  //    return ret
  //  }
  
  //  public func add( i: State) {
  //    if !self.states.contains(i) {
  //      self.states.insert(i)
  //    }
  //  }
  
  
  /*
   public func add( i: State, j: State, duration: Double, count: Int = 1) {
   i.add(state: j, duration: duration, count: count)
   self.states.insert(i)
   self.states.insert(j)
   }
   */
  
  public func update( i: State, j: State, duration: Double, count: Int = 1) {
    if !self.states.contains(i) {
      self.states.insert(i)
    }
    
    if let idx = self.states.index(of: j) {
      self.states[idx].update(state: i, duration: duration, count: count)
    } else {
      j.update(state: i, duration: duration, count: count)
      self.states.insert(j)
    }
    self.npoints += count
  }
  
  public func contains ( _ state: State ) -> Bool {
    // Test if a given state is in the sketch.
    //    if self.transitionStates.filter({$0 == state}).count > 0 {
    //      return true
    //    }
    return self.states.contains(state)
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
  
  
  public func merge( other: SemiMarkov ) {
    /*
     Merge this model with other.
     
     Notes
     -----
     1. If memoizing return results, this would have to reset the caches.
     */
    for s1 in other.states {
      if !self.contains(s1) {
        self.states.insert(s1)
      } else {
        let target = self.states.filter({$0.id == s1.id})[0]
        for s2 in s1.connections {
          if let idx = s1.transitionMap[s2] {
            if let s2state = self.states.filter({$0.id == s2}).first   {
              //= self.states.filter({$0.id == s2})[0]
              target.merge(state: s2state, transition: s1.transitions[idx]  )
            }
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
      for state in self.states {
        if state != remove {
          let tto = self.transition_count(i: state, j: remove)
          total += tto
          trans_to[state.id] = tto
          trans_from[state.id] = self.transition_count(i: remove, j: state)
        }
      }
      
      if total > 0 {
        for s1 in self.states {
          for s2id in s1.connections {
            if s1 != remove && s2id != remove.id {
              if let s2state = self.states.filter({$0.id == s2id}).first {
                let count = trans_from[s1.id]! * trans_to[s2id]! / total
                // TODO: update durations/holding times?
                s1.counterAdd(state: s2state, count: count)
              }
            }
          }
        }
      }
      self._discard_state(discard: remove)
    }
  }
  
  func _remove_all( removes: Set<State> ) {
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
    for s in self.states {
      self._discard_transition(i: discard, j: s)
      self._discard_transition(i: s, j: discard)
    }
  }
  
  func batch( transitions: Array<(State, State, Double)> ) {
    // No checks, no nothing... just batch processing, pure and simple!
    for (i, j, duration) in transitions {
      self.update(i: i, j: j, duration: duration)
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
    for s1 in self.states {
      for s2id in s1.connections {
        if let s2state = self.states.filter({$0.id == s2id}).first  {
          if self.transition_probability(i: s1, j: s2state) <= 1e-6 {
            self._discard_transition(i: s1, j: s2state)
          }
        }
      }
    }
    var frequent = Array(self.states)
    if least > 0 {
      frequent = frequent.filter{ self.visitation_count(state: $0) > least}
    }
    if topn > 0 {
      let nfrequent = frequent.sorted{ return self.visitation_count(state: $0) < self.visitation_count(state: $1) }
      var limited = Array<State>()
      var ct = 0
      while ct < min(nfrequent.count, topn) {
        limited.append(nfrequent[ct])
        ct += 1
      }
      frequent = limited
    }
    
    //    let removes = self.states.filter{ state in
    //      frequent.filter({$0 == state }).count == 0
    //    }
    let removes: Set<State> = self.states.subtracting(Set(frequent))
    
    self._remove_all(removes: removes)
    /*# TODO: May be sufficient to simply 'discard' states instead of
     # 'safely' removing them? Discarding throws away data... but probably
     # not worth the effort of a) maintaining removal code, and b) overhead
     # of removing things nicely?*/
  }
}
