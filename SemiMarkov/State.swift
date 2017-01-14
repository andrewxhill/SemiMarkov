//
//  State.swift
//  SemiMarkov
//
//  Created by Andrew Hill on 1/13/17.
//  Copyright © 2017 Set. All rights reserved.
//

import Foundation
import StreamHist

public class State: Hashable {
  var connections = Array<String>()
  var transitions = Array<Transition>()
  var transitionMap = [String: Int]()
  var id = ""
  
  public init(id: String) {
    self.id = id
  }
  
  public func update(state: State, duration: Double, count: Int) {
    if let index = self.transitionMap[state.id] {
      self.transitions[index].update(duration: duration, count: count)
      self.storeConnection(state: state)
    } else {
      self.add(state: state, duration: duration, count: count)
    }
  }
  
  public func add(state: State, duration: Double, count: Int) {
    let trans = Transition()
    trans.update(duration: duration, count: count)
    self.transitions.append(trans)
    self.transitionMap[state.id] = self.transitions.count - 1
    self.storeConnection(state: state)
  }
  
  public func storeConnection(state: State) {
    if self.connections.filter({$0 == state.id}).count == 0 {
      self.connections.append(state.id)
    }
  }
  
  public func contains ( _ state: State ) -> Bool {
    // Test if a given state is in the sketch.
    if self.connections.filter({$0 == state.id}).count == 0  {
      return true
    }
    return false
  }
  
  public func merge(state: State, transition: Transition) {
    if let index = transitionMap[state.id] {
      self.transitions[index].holding.merge(transition.holding)
      self.transitions[index].counter += transition.counter 
    } else {
      self.transitions.append(transition)
      transitionMap[state.id] = self.transitions.count - 1
      self.storeConnection(state: state)
    }
  }
  
  public func counter(state: State) -> Int {
    if let index = self.transitionMap[state.id] {
      return self.transitions[index].counter
    }
    return 0
  }
  
  public func duration_density(state: State, x: Double) -> Double {
    if let index = self.transitionMap[state.id] {
      let trans = self.transitions[index]
      return trans.duration_density(x)
    }
    return 0
  }
  
  public func counterAdd(state: State, count: Int) {
    if let index = self.transitionMap[state.id] {
      self.transitions[index].counter += count
    }
  }
  
  public func remove(remove: State) {
    if let index = self.transitionMap[remove.id] {
      self.transitions.remove(at: index)
      var start = false
      for id in transitionMap.keys {
        if start {
          transitionMap[id] = transitionMap[id]! - 1
        }
        if id == remove.id {
          start = true
        }
      }
      self.transitionMap.removeValue(forKey: remove.id)
    }
    if let index = self.connections.index(where: { (S) -> Bool in S == remove.id }) {
      self.connections.remove(at: index)
    }
  }
  
  open var hashValue: Int {
    get {
      return self.id.hashValue
    }
  }
}

public func ==(lhs: State, rhs: State) -> Bool {
  return lhs.id == rhs.id }
public func !=(lhs: State, rhs: State) -> Bool {
  return !(lhs.id == rhs.id)
}
