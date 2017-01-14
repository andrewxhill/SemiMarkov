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
  var current_duration: Double = 0.0
  
  public init() {
    self.model = SemiMarkov()
    self.npoints = 0
    self.current_time = Date()
  }
  
  public var count: Int {
    return self.model.count
  }
  
  public var transitionCount: Int {
    return self.model.transitionCount
  }
  
  public var states: Set<State> {
    return self.model.states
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
  
  
  public func add( state: State, duration: Double ) {
    
    if self.current_state == nil {
      self.model.add(i: state)
      self.current_state = state
      self.current_time = Date()
      self.current_duration = duration
    } else if state != self.current_state {
      self.model.update(i: state, j: self.current_state!, duration: duration, count: 1)
      self.current_state = state
      self.current_time = Date()
      self.current_duration = duration 
    }
    self.npoints += 1  // Update count of points seen so far
  }
  
  
//  public func update( state: State, duration: Double ) {
//    if self.current_state == nil {
//      self.add(state: state, duration: duration)
//    } else if state == self.current_state {
//      
//    } else {
//      print("add another")
//      self.model.update(i: state, j: self.current_state!, duration: duration, count: 1)
//      self.current_state = state
//      self.current_time = Date()
//    }
//    self.npoints += 1  // Update count of points seen so far
//  }
  
  public func query( paths: Array<(State, State, Double)>, use_duration: Bool = true) -> Array<(State, State, Double, Double, Double)>  {
    // Query the underlying SemiMarkov model.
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
