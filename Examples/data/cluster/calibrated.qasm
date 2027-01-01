OPENQASM 3;
defcalgrammar "openpulse";

// A qubit whose X gate and measurement the program calibrates itself.
cal {
    port q0_mw;
    port q0_res;
    // The drive, the readout tone, and what comes back on the readout line.
    frame q0_01 = newframe(q0_mw, 5.1e9, 0.0);
    frame q0_ro = newframe(q0_res, 7.2e9, 0.0);
    @qrace.clock q0.ro
    frame q0_acquire = newframe(q0_res, 7.2e9, 0.0);
    waveform tone = constant(0.2, 300ns);
}

defcal x $0 {
    play(q0_01, drag(0.4, 20ns, 5ns, 1e-10));
}

defcal measure $0 -> bit {
    play(q0_ro, tone);
    delay[100ns] q0_acquire;
    return capture_v2(q0_acquire, 200ns);
}

qubit q;
bit c;

reset q;
x q;
c = measure q;
