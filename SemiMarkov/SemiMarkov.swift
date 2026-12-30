//
//  SemiMarkov.swift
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

///  A semi-Markov model with approximate durations.
public class SemiMarkov {
  
  public init() {}

  /// The set of States being tracked by this model.
  public var states = Set<State>()
   
  /// The count of States being tracked by this model.
  public var stateCount: Int {
    return states.count
  }
  
  /// The total number of state transitions this model has seen.
  public var transitionCount: Int {
    var transitions = 0
    for state in states {
      for transition in state.transitions {
        transitions += transition.counter
      }
    }
    return transitions
  }
  
  /**
  Add a state transition to the model.

  - Parameters:
    - i: The start State.
    - j: The end State.
    - duration: The total time spent at i before transitioning to j.
    - count: The 'weight' of this transition.
  */
  public func update( i: State, j: State, duration: Double, count: Int = 1 ) {
    if !states.contains(j) {
      states.insert(j)
    }
    if let idx = states.index(of: i) {
      states[idx].update(state: j, duration: duration, count: count)
    } else {
      i.update(state: j, duration: duration, count: count)
      states.insert(i)
    }
  }
  
  /**
  Add multiple state transitions to the model at once.
   
  - Parameters:
    - transitions: An Array of state transition tuples with elements equivalent
      to those required by the update method: (state i, state j, duration).
  */
  public func batch( transitions: Array<(State, State, Double)> ) {
    // No checks, no nothing...
    for (i, j, duration) in transitions {
      update(i: i, j: j, duration: duration)
    }
  }
  
  /** 
  Test if a given state is in the model.

  - Parameters:
    - state: The State to check for.
  */
  public func contains ( _ state: State ) -> Bool {
    return states.contains(state)
  }
  
  /**
  Return query result of path.
   
  - Parameters:
    - paths: An Array of state transition tuples (start, end, duration).
    - useDuration: Whether take into account duration when computing
      probabilities.
  
  - Returns: An Array of tuples with state transitions and corresponding
    probabilities. The tuple also includes the joint probability of the query
    'chain': (start, end, duration, probability, joint probability)
   
  */
  public func query( paths: Array<(State, State, Double)>, useDuration: Bool )
    -> Array<(State, State, Double, Double, Double)> {
    
    var probs = Array<Double>()
    for (s1, s2, d) in paths {
      var prob = transitionProbability(i: s1, j: s2)
      if useDuration {
        prob *= durationDensity(i: s1, j: s2, d: d)
      }
      probs.append(prob)
    }
    let jointProbability = probs.reduce(1.0, {$0 * $1})
    var results = Array<(State, State, Double, Double, Double)>()
    for ((s1, s2, d), prob) in zip(paths, probs) {
      results.append((s1, s2, d, prob, jointProbability))
    }
    return results
  }
  
//  /**
//  Merge this model with other.
//   
//  - Parameters:
//    - other: The other SemiMarkov model to merge with this one.
//  */
//  // TODO: Move this to a wrapper class?
//  public func merge( other: SemiMarkov ) {
//    for s1 in other.states {
//      if !contains(s1) {
//        states.insert(s1)
//      } else {
//        let target = states.filter({$0.id == s1.id})[0]
//        for s2 in s1.connections {
//          if let idx = s1.transitionMap[s2] {
//            if let s2state = states.filter({$0.id == s2}).first   {
//              //= states.filter({$0.id == s2})[0]
//              target.merge(state: s2state, transition: s1.transitions[idx]  )
//            }
//          }
//        }
//      }
//    }
//  }
  
  /**
  Visitation count from and to state.
   
  - Parameters:
    - state: The State to count visitations to and from.
  */
  func visitationCount( state: State ) -> Int {
    return visitationFrom(state: state) + visitationTo(state: state)
  }
  
  /**
  Visitation count from state.
  
  - Parameters:
    - state: The State to count visitations from.
  */
  private func visitationFrom( state: State ) -> Int {
    var result = 0
    for s in states {
      result += transitionCount(i: state, j: s)
    }
    return result
  }

  /**
  Visitation count to state.
   
   - Parameters:
     - state: The State to count visitations to.
  */
  private func visitationTo( state: State ) -> Int {
    var result = 0
    for s in states {
      result += transitionCount(i: s, j: state)
    }
    return result
  }
  
  /**
  Transition count from state i to state j.
   
  - Parameters:
    - i: The start State.
    - j: The end State.
  */
  public func transitionCount( i: State, j: State ) -> Int {
    if contains(i) {
      if i.contains(j) {
        return i.counter(state: j)
      }
    }
    return 0
  }
  
  /**
  Transition probability from state i to state j.
 
  - Parameters:
    - i: The start State.
    - j: The end State.
  */
  public func transitionProbability( i: State, j: State ) -> Double {
    var prob = 0.0
    if contains(i) {
      if i.contains(j) {
        prob = Double(i.counter(state: j))/Double(visitationFrom(state: i))
      }
    }
    return max(prob, 1e-6)
  }
  
  /**
  Probability of waiting at state i for duration d before transition to j.
 
  - Parameters:
    - i: The start State.
    - j: The end State.
    - d: The total duration at state i.
  */
  private func durationDensity( i: State, j: State, d: Double ) -> Double {
    var prob = 0.0
    if contains(i) {
      if i.contains(j) {
        prob = i.durationDensity(state: j, d: d)
      }
    }
    return max(prob, 1e-6)
  }

  /**
  Remove the given State from the model, ajusting counts accordingly.
   
  - Parameters:
    - remove: The state to remove from the model.
  */
  private func removeState( remove: State ) {
    if contains(remove) {
      var transTo = [String: Int]()
      var transFrom = [String: Int]()
      var total = 0

      for state in states {
        if state != remove {
          let tto = transitionCount(i: state, j: remove)
          total += tto
          transTo[state.id] = tto
          transFrom[state.id] = transitionCount(i: remove, j: state)
        }
      }
      
      if total > 0 {
        for s1 in states {
          for s2id in s1.connections {
            if s1 != remove && s2id != remove.id {
              if let s2state = states.filter({$0.id == s2id}).first {
                let count = transFrom[s1.id]! * transTo[s2id]! / total
                // TODO: Update durations/holding times?
                s1.counterAdd(state: s2state, count: count)
              }
            }
          }
        }
      }
      discardState(discard: remove)
    }
  }
  
  /// Remove states from the resulting model, with proper cleanup.
  private func removeAll( removes: Set<State> ) {
    for s in removes {
      removeState(remove: s)
    }
  }
  
  /// Removes a Transition, without doing cleanup.
  private func discardTransition( i: State, j: State ) {
    if contains(i) {
      i.remove(remove: j)
    }
  }
  
  /// Removes a State and its corresponding Transitions, without doing cleanup.
  private func discardState( discard: State ) {
    for s in states {
      discardTransition(i: discard, j: s)
      discardTransition(i: s, j: discard)
    }
  }
  
  /**
  Clean model by removing unlikely transitions and infrequent states.
   
  - Parameters:
    - top: If topN is not None, then only keep the topn states in terms
      of total visitation count.
    - least: Drop all States with a total visitation count less than least.
  */
  public func clean( top: Int = 0, least: Int = 0 ) {
    for s1 in states {
      for s2id in s1.connections {
        if let s2state = states.filter({$0.id == s2id}).first {
          if transitionProbability(i: s1, j: s2state) <= 1e-6 {
            discardTransition(i: s1, j: s2state)
          }
        }
      }
    }
    var frequent = Array(states)
    if least > 0 {
      frequent = frequent.filter{ visitationCount(state: $0) > least }
    }
    if top > 0 {
      let nfrequent = frequent.sorted{
        return visitationCount(state: $0) < visitationCount(state: $1)
      }
      var limited = Array<State>()
      var ct = 0
      while ct < min(nfrequent.count, top) {
        limited.append(nfrequent[ct])
        ct += 1
      }
      frequent = limited
    }
    let removes: Set<State> = states.subtracting(Set(frequent))
    removeAll(removes: removes)
  }
}
