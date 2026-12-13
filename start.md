# Fault-Tolerant Systems: start here

A design can keep running and still fail its contract. Define what counts as a correct result, how late is too late, and which parts may fail together before choosing redundancy. A model with independent replicas and a perfect voter answers a different question from one with shared inputs, power, or a flaky voter.

![Three independent replica results feed a voter. A common input fault can defeat all three.](images/voter.svg)

## Reading routes

- Start with [faults, errors and failures](chapters/01.md), then compare [hardware redundancy](chapters/02.md) with [data and coding redundancy](chapters/03.md).
- Compare ways of preserving service in [networks](chapters/04.md), [software](chapters/05.md), and [checkpoints](chapters/06.md). Check the assumptions against the [case studies](chapters/07.md) and distinguish [fabrication yield](chapters/08.md) from field reliability.
- Read the assurance boundaries for [cryptographic systems](chapters/09.md), then [evaluate a reliability model](chapters/10.md) without confusing a simulated result with evidence about a deployed system.

## Rare-event lab

[Python](examples/python/rare_event.py), [Python tests](examples/python/test_rare_event.py), and [Rust](examples/rust/rare_event.rs) sum all eight fault masks of a three-replica voter with an ideal voter and independent faults. They compare sampling from the real rate with sampling from a proposal rate and reweighting each failure.

At a per-replica fault rate of 0.001, the exact voter failure probability is 0.000002998. Using a proposal rate of 0.5 yields about 200,347 times less variance per draw in this example. A naïve experiment with 100,000 independent trials still has around a 74.1% chance of seeing zero failures. None of these figures measure runtime or characterize correlated replicas.

Run both implementations and their tests using the [rare-event lab instructions](examples/rare-event.md).

## Majority-voter lab

[Run the SystemVerilog lab](examples/tmr.md) to check what majority voting can mask and what a shared bad input can conceal. The mismatch indicator is a diagnostic, not a proof of correctness. Keep that distinction when scaling a voter to a wider word: a bitwise vote can build a value no one replica returned.
