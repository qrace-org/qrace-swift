OPENQASM 3;
include "stdgates.inc";

// Entangles two qubits and reads both: each run gives 00 or 11.
qubit[2] q;
bit[2] c;

reset q;
h q[0];
cx q[0], q[1];
c = measure q;
