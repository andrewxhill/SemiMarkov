//
//  State.swift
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

///  A single 'state' in a semi-Markov model.
public class State: Hashable {
  
  /// An Array of connections from this State.
  var connections = Array<String>()
  /// The set (Array) of Transitions associated with this State.
  var transitions = Array<Transition>()
  /// A mapping of State ids to Transitions.
  var transitionMap = [String: Int]()
  /// This State's id.
  var id = ""
  
  /// Initialize a new State with the given id.
  public init( id: String ) {
    self.id = id
  }
  
  /**
  Update this state with new transition information.
   
  - Parameters:
    - state: The State to which this State is connected.
    - duration: The duration at this State.
    - count: The number of additional times this State transitions to state.
  */
  public func update( state: State, duration: Double, count: Int ) {
    if let index = transitionMap[state.id] {
      transitions[index].update(duration: duration, count: count)
//      storeConnection(state: state)
    } else {
      add(state: state, duration: duration, count: count)
    }
  }

  /**
  Add a new future state transition to this State.
   
  - Parameters:
    - state: The State to which this State is connected.
    - duration: The duration at this State.
    - count: The number of additional times this State transitions to state.
  */
  private func add( state: State, duration: Double, count: Int ) {
    let trans = Transition()
    trans.update(duration: duration, count: count)
    transitions.append(trans)
    transitionMap[state.id] = transitions.count - 1
    storeConnection(state: state)
  }
  
  /**
  Starting 'tracking' a new State.
   
  - Parameters:
    - state: The State to which this State is connected.
  */
  private func storeConnection( state: State ) {
    if connections.filter({$0 == state.id}).count == 0 {
      connections.append(state.id)
    }
  }
  
  /**
  Test if a given State is connected to this State.
   
  - Parameters:
    - state: The State to check for.
  */
  public func contains( _ state: State ) -> Bool {
    if connections.filter({$0 == state.id}).count > 0  {
      return true
    }
    return false
  }
  
//  /**
//  Merge a given State and corresponding Transition into this State.
//   
//  - Parameters:
//    - state: The State to add to this State.
//    - transition: The Transition that describes the move from this State.
//  */
//  // TODO: Move this to a wrapper class?
//  public func merge( state: State, transition: Transition ) {
//    if let index = transitionMap[state.id] {
//      transitions[index].holding.merge(transition.holding)
//      transitions[index].counter += transition.counter
//    } else {
//      transitions.append(transition)
//      transitionMap[state.id] = transitions.count - 1
//      storeConnection(state: state)
//    }
//  }
  
  /**
  Return the number of transitions from this State to state.
   
  - Parameters:
    - state: The State to which this State is connected.
   
  - Returns: An integer denoting the total number of times this State has
    transitioned to state.
  */
  public func counter( state: State ) -> Int {
    if let index = transitionMap[state.id] {
      return transitions[index].counter
    }
    return 0
  }
  
  /**
  Estimate a probability density value for a given duration.
   
  - Parameters:
    - state: The State to which a duration density calculation should be made.
    - d: The duration for which to estimate a probability density value.
   
  - Returns: A probability density estimate from the duration distribution.
  */
  public func durationDensity( state: State, d: Double ) -> Double {
    if let index = transitionMap[state.id] {
      return transitions[index].durationDensity(d)
    }
    return 0
  }

  /**
  Update the number of times this State has transitioned to state.
   
  - Parameters:
    - state: The State to which this State has transitioned.
    - count: The additional count of transitions from this State to state.
  */
  public func counterAdd( state: State, count: Int ) {
    if let index = transitionMap[state.id] {
      transitions[index].counter += count
    }
  }
  
  /**
  Remove a given state from the set of States this state can transition to.
   
  - Parameters:
    - state: The State to which this State should no longer transition.
  */
  public func remove( remove: State ) {
    if let index = transitionMap[remove.id] {
      transitions.remove(at: index)
      var start = false
      for id in transitionMap.keys {
        if start {
          transitionMap[id] = transitionMap[id]! - 1
        }
        if id == remove.id {
          start = true
        }
      }
      transitionMap.removeValue(forKey: remove.id)
    }
    if let index = connections.index(where: { (S) -> Bool in S == remove.id }) {
      connections.remove(at: index)
    }
  }
  
  /// Hash value from this State's id.
  open var hashValue: Int {
    get {
      return id.hashValue
    }
  }
}

/// Equality comparison for two State objects.
public func ==( lhs: State, rhs: State ) -> Bool {
  return lhs.id == rhs.id
}

/// Inequality comparison for two State objects.
public func !=( lhs: State, rhs: State ) -> Bool {
  return !(lhs.id == rhs.id)
}
