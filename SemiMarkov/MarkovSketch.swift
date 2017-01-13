//
//  MarkovSketch.swift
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


public class MarkovSketch {
  
  var model: SemiMarkov = SemiMarkov()
  var npoints: Int = 0
  var current_state: State?
  var current_time: Date = Date()
  
  public init() {
    self.model = SemiMarkov()
    self.npoints = 0
    self.current_time = Date()
  }
  
  public func add( state: State, time: Date ) {
    /*'''Add an event to the sketch.
     
     Parameters
     ----------
     event : tuple
     Event must of the form: (state, time)
     '''*/
    if self.current_state == nil {
      self.current_state = state
      self.current_time = time
    } else if state != self.current_state {
      let duration = time.timeIntervalSince1970 - self.current_time.timeIntervalSince1970
      self.model.update(i: state, j: self.current_state!, duration: duration, count: 1)
      self.current_state = state
      self.current_time = time
    }
    //# Otherwise, no new state, so no event has taken place...
    self.npoints += 1  // Update count of points seen so far
  }
  
  public var count: Int {
    // Number of states in the underlying SemiMarkov model.
    return self.model.transitionStates.count
    
  }
  
  public func query( paths: Array<(State, State, Double)>, use_duration: Bool = true) -> Array<(State, State, Double, Double, Double)>  {
    //'''Query the underlying SemiMarkov model.'''
    return self.model.query(paths: paths, use_duration: use_duration)
  }
  
  public func contains ( state: State) -> Bool {
    //'''Test if a given state is in the underlying SemiMarkov model.'''
    return self.model.contains(state)
    
  }
  
  func batch( states: Array<State>, times: Array<Date> ) {
    //# No checks, no nothing... just batch processing, pure and simple
    for (state, time) in zip(states, times) {
      self.add(state: state, time: time)
    }
  
  }
  /*
  func trim(_ freq: Int = 1) -> Array<State> {
    //'''Return SemiMarkov model with state visitation counts < freq removed.
    
    return self.model.clean(least: freq)
    
  }
  */
  public var states: Array<State> {
    return self.model.transitionStates
  }
  
  /*
   func query( path, use_duration=True) {
   /*'''Return query result of path.
   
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
   '''*/
   probs = []
   for s1, s2, d in path {
   prob = self.transition_probability(s1, s2)
   if use_duration {
   prob *= self.duration_density(s1, s2, d)
   }
   probs.append(prob)
   }
   return reduce(lambda x, y: x * y, probs, 1.0), list(zip(path, probs))
   
   }
   */
  /*
   func plot() {
   //# We hide the plotting modules here so that we don't need them to
   //# testing and play with models... only to plot
   import pygraphviz
   import tempfile
   from matplotlib.image import imread
   import matplotlib.pyplot as plt
   G = pygraphviz.AGraph(directed=True)
   for state in self.states {
   color = 'blue'
   G.add_node(state, color=color)
   
   for i, a in enumerate(self.states) {
   for j, b in enumerate(self.states) {
   p = round(self.transition_probability(a, b), 4)
   if p > 0:  # Only include 'valid' edges
   G.add_edge(a, b, label=p)
   
   with tempfile.NamedTemporaryFile() as tf {
   G.draw(tf.name, format='png', prog='dot')
   img = imread(tf.name)
   plt.imshow(img)
   plt.axis('off')
   return plt.gcf()
   
   }
   */
}
