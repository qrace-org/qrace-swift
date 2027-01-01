OPENQASM 3;
include "stdgates.inc";

// Puts a qubit halfway between its two states and reads it out.
qubit q;
bit c;

reset q;
h q;
c = measure q;
