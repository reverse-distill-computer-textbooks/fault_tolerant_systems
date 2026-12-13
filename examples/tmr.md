# A majority voter and its limits

Compile the synthesizable voter and a simulation-only bench from the repository root:

```sh
iverilog -g2012 -s tmr_tb -o /tmp/tmr-lab examples/systemverilog/tmr_voter.sv examples/systemverilog/tmr_tb.sv
vvp /tmp/tmr-lab
```

The design samples three **aligned** replica results when `in_valid` is high at the rising clock edge. Its registered output becomes available after that edge; a downstream synchronous stage can consume it at the following edge. There is no backpressure handshake. On an invalid cycle the data and disagreement registers hold their previous values, but `out_valid` is low. The synchronous active-high reset takes priority and clears all output registers. Width `W` must be positive.

The [voter](systemverilog/tmr_voter.sv) votes on each bit independently. For example, reference `0000` and replicas `0001`, `0010`, `0100` produce correct vote `0000`, disagreement `0111`. No whole word was right, but each bit has a correct majority. When two replicas are wrong **at the same bit**, the bit vote is wrong. If all three agree on the same wrong bit, disagreement is zero there. An unflagged result therefore does not establish correctness.

The [self-checking testbench](systemverilog/tmr_tb.sv) compares the gate-expression voter against a count-per-bit oracle. It exercises 65,536 input/local-mask combinations, 256 shared-input combinations (240 unanimous wrong outcomes), 16 invalid gaps, two resets, and a restart capture. XOR masks test controlled Boolean disagreement; they do not model circuit faults or their probabilities. A single voter is itself a single point of failure; shared input, clock, reset, and supply are also outside its protection. The simulation makes no claim about timing closure, metastability, or unknown-valued input.
