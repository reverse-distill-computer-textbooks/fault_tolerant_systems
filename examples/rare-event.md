# Rare events in a three-replica voter

The output is wrong when at least two of three independent replicas are wrong. The voter itself is perfect. With per-replica probability `p`, the true probability is `3*p^2*(1-p)+p^3`. A sample from an alternate independent rate `q` gives zero unless the voter fails. On a failing mask with `k` replica faults, multiply by the ratio of the target mask probability to the sampling mask probability. Summing all eight masks gives the exact mean and the per-draw variance of that estimator without needing random draws.

Run from the repository root:

```sh
python3 examples/python/rare_event.py
python3 -m unittest discover -s examples/python -p test_rare_event.py -v
rustc --edition=2021 examples/rust/rare_event.rs -o /tmp/rare-event
/tmp/rare-event
rustc --edition=2021 --test examples/rust/rare_event.rs -o /tmp/rare-event-test
/tmp/rare-event-test
```

The two ports check a 19×19 rate grid against a separate closed-form calculation using the multiplicities of the four fault counts. On the demo, using `q=0.5` means the weighted estimator gets more than 200,000 times less variance **per draw**. That is neither a wall-clock result nor evidence about a system with shared power, a faulty voter, or correlated failures. A different proposal can make variance worse. Try `p=0.2,q=0.01` and look for a large weight attached to an unusually rare proposal sample.
