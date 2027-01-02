OPENQASM 3;
defcalgrammar "openpulse";
include "device.inc";

input int elements;
input int points;
input array[float, elements, points] mw_amplitudes;

qubit[elements] q;

for int point in [0:points - 1] {
    for int element in [0:elements - 1] {
        reset q[element];
        drive(mw_amplitudes[element, point]) q[element];
        measure q[element];
    }
}
