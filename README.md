# SemiMarkov

A small Swift model that learns how someone moves between places: where they tend to go next, and how long they stay first. Carson Farmer and I wrote it at Set in January 2017.

Each place is a state. For every move, the model counts the transition and adds the length of the stay to a small streaming histogram. It updates one move at a time and doesn't keep the list of moves.

## Example

```swift
import SemiMarkov

let model = SemiMarkov()
let home = State(id: "home")
let work = State(id: "work")
let gym = State(id: "gym")

// from, to, hours at the first place
model.batch(transitions: [(home, work, 14), (work, home, 9), (home, work, 15), (work, gym, 8)])

model.transitionProbability(i: work, j: gym)  // 0.5
```

`query` scores a path of several moves, with or without the length of each stay.

## 2026 fix

The 2017 version stored each move under the wrong place, so `transitionProbability` could return the odds of the reverse move, or a number above 1. The 2017 tests rarely caught it. The fix is in one commit, with a test for it.

## Building it

The code is Swift 3 for iOS 10, and its CocoaPods libraries are in the repo. In 2026 I ran the tests on a Mac with a stand-in for Realm. I haven't built the iOS project with a current Xcode.

## Credits

It's based on Carson's Python library [predicure](https://github.com/carsonfarmer/predicure), and he wrote most of the tests. The histogram is an early version of [StreamHist](https://github.com/andrewxhill/StreamHist), included here.

MIT license, with predicure's BSD license included.
