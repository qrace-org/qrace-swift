OPENQASM 3;
include "stdgates.inc";

// Reads a qubit out, and puts it back in its ground state if it was found excited.
qubit q;
bit[2] c;

reset q;
h q;
c[0] = measure q;
if (c[0]) {
    x q;
}
c[1] = measure q;
