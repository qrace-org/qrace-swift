// This code is part of qrace.
//
// (C) Copyright Chalmers Next Labs AB 2026
//
// This code is licensed under the Apache License, Version 2.0. You may
// obtain a copy of this license in the LICENSE file in the root directory
// of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
//
// Any modifications or derivative works of this code must retain this
// copyright notice, and modified files need to carry a notice indicating
// that they have been altered from the originals.
//
// Generated from the abi.json of qrace by qrace-control-bindgen. Do not edit.

import CQrace

extension QraceLayer {
    /// The version of the library this was generated from.
    static let version = "2027.1.10"

    static func check(_ status: Int32) throws {
        if status == 0 {
            return
        }
        throw LibraryFailure.make(
            status: Status.read(status),
            message: readText(qrace_last_error_message()) ?? "",
            line: qrace_last_error_line(),
            column: qrace_last_error_column(),
            detail: nil
        )
    }

    static func takeText(_ text: UnsafeMutablePointer<CChar>?) -> String? {
        defer { qrace_free_string(text) }
        return readText(text)
    }

    /// Makes the circuit that adds a number to another: `b` becomes `a + b`, and `a` stays. Its
    /// inverse subtracts.
    ///
    /// The registers are `a` and `b`, of `num_state_qubits` each with the lowest bit first, then
    /// `carry`, one qubit that is flipped where the sum is too large for `b`, and `helper`, one
    /// qubit that has to be 0 and is 0 again after. More than 10,000 qubits a number are
    /// `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func adder(numStateQubits: Int) throws -> QuantumCircuit {
        let numStateQubitsNative = numStateQubits
        var circuitNative: OpaquePointer?
        try check(qrace_adder(numStateQubitsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Cancels a booking of the backend that has not started.
    static func backendCancelBooking(backend: Backend?, bookingId: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        let bookingIdNative = try arena.copyText(bookingId)
        try check(qrace_backend_cancel_booking(backendNative, bookingIdNative))
    }

    /// Moves a booking of the backend that has not started to other times, in seconds since 1970, in
    /// UTC. One that cannot be moved there stays as it is. One for calibration has to be approved again.
    static func backendChangeBooking(backend: Backend?, bookingId: String?, startsAt: Double, endsAt: Double) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        let bookingIdNative = try arena.copyText(bookingId)
        let startsAtNative = startsAt
        let endsAtNative = endsAt
        try check(qrace_backend_change_booking(backendNative, bookingIdNative, startsAtNative, endsAtNative))
    }

    /// Books the backend from `starts_at` to `ends_at`, in seconds since 1970, in UTC. Meanwhile it runs
    /// only the jobs of the token's user. The token must be for no project.
    ///
    /// On success `*booking_id` is the id of the booking, text to free with `qrace_free_string`; on
    /// failure it is null.
    static func backendCreateBooking(backend: Backend?, startsAt: Double, endsAt: Double) throws -> String? {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        let startsAtNative = startsAt
        let endsAtNative = endsAt
        var bookingIdNative: UnsafeMutablePointer<CChar>?
        try check(qrace_backend_create_booking(backendNative, startsAtNative, endsAtNative, &bookingIdNative))
        return takeText(bookingIdNative)
    }

    /// Books the backend as `qrace_backend_create_booking` does, for a project or for calibration.
    /// `options` may be null for the default ones. A cloud that is too old for others refuses, with the
    /// status `QRACE_UNSUPPORTED`, and books nothing.
    ///
    /// On success `*booking_id` is the id of the booking, text to free with `qrace_free_string`; on
    /// failure it is null.
    static func backendCreateBookingWith(
        backend: Backend?,
        startsAt: Double,
        endsAt: Double,
        options: BookingOptions?
    ) throws -> String? {
        defer { withExtendedLifetime(backend) {} }
        defer { withExtendedLifetime(options) {} }
        let backendNative = backend?.pointer
        let startsAtNative = startsAt
        let endsAtNative = endsAt
        let optionsNative = options?.pointer
        var bookingIdNative: UnsafeMutablePointer<CChar>?
        try check(qrace_backend_create_booking_with(backendNative, startsAtNative, endsAtNative, optionsNative, &bookingIdNative))
        return takeText(bookingIdNative)
    }

    /// Asks the cloud what the backend allows in a booking, and writes it to `*rules`.
    static func backendGetBookingRules(backend: Backend?) throws -> BookingRules {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        var rulesNative = CQrace.QraceBookingRules()
        try check(qrace_backend_get_booking_rules(backendNative, &rulesNative))
        return BookingRules.read(rulesNative)
    }

    /// Asks the cloud for the bookings of the backend that have not ended, by when they start.
    ///
    /// On success `*bookings` is a handle to free with `qrace_bookings_free`; on failure it is null.
    static func backendGetBookings(backend: Backend?) throws -> Bookings {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        var bookingsNative: OpaquePointer?
        try check(qrace_backend_get_bookings(backendNative, &bookingsNative))
        return Bookings(bookingsNative)
    }

    /// Writes to `*info` what the server said of the backend when it was asked for it.
    static func backendGetInfo(backend: Backend?) throws -> BackendInfo {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        var infoNative = CQrace.QraceBackendInfo()
        try check(qrace_backend_get_info(backendNative, &infoNative))
        return BackendInfo.read(infoNative)
    }

    /// Asks the cloud for those bookings of the backend that are the token's user's own and have not
    /// ended, by when they start.
    ///
    /// On success `*bookings` is a handle to free with `qrace_bookings_free`; on failure it is null.
    static func backendGetMyBookings(backend: Backend?) throws -> Bookings {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        var bookingsNative: OpaquePointer?
        try check(qrace_backend_get_my_bookings(backendNative, &bookingsNative))
        return Bookings(bookingsNative)
    }

    /// Asks the server for the gates of the backend and the qubits it couples, as its latest
    /// calibration has them: what to transpile a circuit to before it is run.
    ///
    /// On success `*target` is a handle to free with `qrace_target_free`; on failure it is null.
    static func backendGetTarget(backend: Backend?) throws -> Target {
        defer { withExtendedLifetime(backend) {} }
        let backendNative = backend?.pointer
        var targetNative: OpaquePointer?
        try check(qrace_backend_get_target(backendNative, &targetNative))
        return Target(targetNative)
    }

    /// Sends circuits to be run, as one job, without waiting for it. `options` may be null for the
    /// default ones.
    ///
    /// Qubit 0 of a circuit is qubit 0 of the backend, which refuses a gate on two qubits that it does
    /// not couple: a circuit of several qubits is best transpiled to `qrace_backend_get_target` first.
    ///
    /// On success `*job` is a handle to free with `qrace_job_free`; on failure it is null.
    static func backendRun(backend: Backend?, circuits: Circuits?, options: RunOptions?) throws -> Job {
        defer { withExtendedLifetime(backend) {} }
        defer { withExtendedLifetime(circuits) {} }
        defer { withExtendedLifetime(options) {} }
        let backendNative = backend?.pointer
        let circuitsNative = circuits?.pointer
        let optionsNative = options?.pointer
        var jobNative: OpaquePointer?
        try check(qrace_backend_run(backendNative, circuitsNative, optionsNative, &jobNative))
        return Job(jobNative)
    }

    /// Gives the backend at `index`, from 0, as a handle of its own.
    ///
    /// On success `*backend` is a handle to free with `qrace_backend_free`; on failure it is null.
    static func backendsGetBackend(backends: Backends?, index: Int) throws -> Backend {
        defer { withExtendedLifetime(backends) {} }
        let backendsNative = backends?.pointer
        let indexNative = index
        var backendNative: OpaquePointer?
        try check(qrace_backends_get_backend(backendsNative, indexNative, &backendNative))
        return Backend(backendNative)
    }

    /// Writes to `*count` how many backends there are.
    static func backendsGetCount(backends: Backends?) throws -> Int {
        defer { withExtendedLifetime(backends) {} }
        let backendsNative = backends?.pointer
        var countNative = Int()
        try check(qrace_backends_get_count(backendsNative, &countNative))
        return countNative
    }

    /// Makes the options of a booking: for the jobs of the token's user.
    ///
    /// On success `*options` is a handle to free with `qrace_booking_options_free`; on failure it is null.
    static func bookingOptionsNew() throws -> BookingOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_booking_options_new(&optionsNative))
        return BookingOptions(optionsNative)
    }

    /// Sets the project whose jobs go first, whoever of its members runs them, by its id.
    static func bookingOptionsSetProjectId(options: BookingOptions?, projectId: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let projectIdNative = try arena.copyText(projectId)
        try check(qrace_booking_options_set_project_id(optionsNative, projectIdNative))
    }

    /// Sets why, for the administrator who approves a booking for calibration.
    static func bookingOptionsSetReason(options: BookingOptions?, reason: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let reasonNative = try arena.copyText(reason)
        try check(qrace_booking_options_set_reason(optionsNative, reasonNative))
    }

    /// Sets whether tasks of a type run in the booking. Unless told otherwise, ordinary ones do, and
    /// calibrations do not. For calibration, the user needs leave to book the backend for it, and an
    /// administrator has to approve the booking.
    static func bookingOptionsSetTaskType(options: BookingOptions?, taskType: TaskType, isIncluded: Bool) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let taskTypeNative = taskType.native
        let isIncludedNative = isIncluded
        try check(qrace_booking_options_set_task_type(optionsNative, taskTypeNative, isIncludedNative))
    }

    /// Writes to `*booking` the booking at `index`, from 0.
    static func bookingsGetBooking(bookings: Bookings?, index: Int) throws -> Booking {
        defer { withExtendedLifetime(bookings) {} }
        let bookingsNative = bookings?.pointer
        let indexNative = index
        var bookingNative = CQrace.QraceBooking()
        try check(qrace_bookings_get_booking(bookingsNative, indexNative, &bookingNative))
        return Booking.read(bookingNative)
    }

    /// Writes to `*count` how many bookings there are.
    static func bookingsGetCount(bookings: Bookings?) throws -> Int {
        defer { withExtendedLifetime(bookings) {} }
        let bookingsNative = bookings?.pointer
        var countNative = Int()
        try check(qrace_bookings_get_count(bookingsNative, &countNative))
        return countNative
    }

    /// Writes to `*details` whom the booking at `index` is for, and whether it stays.
    static func bookingsGetDetails(bookings: Bookings?, index: Int) throws -> BookingDetails {
        defer { withExtendedLifetime(bookings) {} }
        let bookingsNative = bookings?.pointer
        let indexNative = index
        var detailsNative = CQrace.QraceBookingDetails()
        try check(qrace_bookings_get_details(bookingsNative, indexNative, &detailsNative))
        return BookingDetails.read(detailsNative)
    }

    /// Writes to `*is_included` whether tasks of a type run in the booking at `index`.
    static func bookingsHasTaskType(bookings: Bookings?, index: Int, taskType: TaskType) throws -> Bool {
        defer { withExtendedLifetime(bookings) {} }
        let bookingsNative = bookings?.pointer
        let indexNative = index
        let taskTypeNative = taskType.native
        var isIncludedNative = Bool()
        try check(qrace_bookings_has_task_type(bookingsNative, indexNative, taskTypeNative, &isIncludedNative))
        return isIncludedNative
    }

    /// Adds a copy of a circuit to the end of the list.
    static func circuitsAdd(circuits: Circuits?, circuit: QuantumCircuit?) throws {
        defer { withExtendedLifetime(circuits) {} }
        defer { withExtendedLifetime(circuit) {} }
        let circuitsNative = circuits?.pointer
        let circuitNative = circuit?.pointer
        try check(qrace_circuits_add(circuitsNative, circuitNative))
    }

    /// Makes a list of circuits, empty, to be sent as one job.
    ///
    /// On success `*circuits` is a handle to free with `qrace_circuits_free`; on failure it is null.
    static func circuitsNew() throws -> Circuits {
        var circuitsNative: OpaquePointer?
        try check(qrace_circuits_new(&circuitsNative))
        return Circuits(circuitsNative)
    }

    /// Writes an OpenQASM 2 program as OpenQASM 3, each statement on the line it was on: the version
    /// becomes 3.0, and `qelib1.inc` becomes `stdgates.inc` with definitions of the gates that file
    /// lacks and the program uses.
    ///
    /// On success `*converted` is text to free with `qrace_free_string`; on failure it is null. A
    /// program that does not say it is OpenQASM 2 is `QRACE_INVALID_INPUT`, and one with an `opaque`
    /// gate `QRACE_UNSUPPORTED`.
    static func convertQasm2(qasm: String?) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        let qasmNative = try arena.copyText(qasm)
        var convertedNative: UnsafeMutablePointer<CChar>?
        try check(qrace_convert_qasm2(qasmNative, &convertedNative))
        return takeText(convertedNative)
    }

    /// Makes counts of keys from elsewhere, as those a device measured: `values[i]` is the count of
    /// `keys[i]`. They are drawn and asked of an observable as those of a simulation are.
    ///
    /// On success `*counts` is a handle to free with `qrace_counts_free`; on failure it is null. Keys
    /// and values that are not as many are `QRACE_INVALID_INPUT`, and so is a key given twice.
    static func countsFromList(keys: [String?], values: [UInt64]) throws -> Counts {
        let arena = Arena()
        defer { arena.free() }
        let keysNative = arena.copyArray(try keys.map { try arena.copyText($0) })
        let keyCountNative = try getLength("key_count", [keys.count])
        let valuesNative = arena.copyArray(values)
        let valueCountNative = try getLength("value_count", [values.count])
        var countsNative: OpaquePointer?
        try check(qrace_counts_from_list(keysNative, keyCountNative, valuesNative, valueCountNative, &countsNative))
        return Counts(countsNative)
    }

    /// Writes to `*entry` the key at `index`, from 0, and its count. The keys are in their order
    /// as text: `00` before `01`.
    static func countsGet(counts: Counts?, index: Int) throws -> Count {
        defer { withExtendedLifetime(counts) {} }
        let countsNative = counts?.pointer
        let indexNative = index
        var entryNative = CQrace.QraceCount()
        try check(qrace_counts_get(countsNative, indexNative, &entryNative))
        return Count.read(entryNative)
    }

    /// Writes to `*count` how many keys the counts have: how many values of the bits were
    /// measured, or how many operations of different names a circuit has.
    static func countsGetCount(counts: Counts?) throws -> Int {
        defer { withExtendedLifetime(counts) {} }
        let countsNative = counts?.pointer
        var countNative = Int()
        try check(qrace_counts_get_count(countsNative, &countNative))
        return countNative
    }

    /// Draws a circuit as text for a terminal, as Qiskit draws one: a line a qubit, a double line
    /// a register of bits. Each line ends with a line break.
    ///
    /// `options` is null, or how to draw it. On success `*drawing` is text to free with
    /// `qrace_free_string`; on failure it is null. An `if` on what is measured is drawn
    /// with both its sides.
    static func draw(circuit: QuantumCircuit?, options: DrawOptions?) throws -> String? {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let optionsNative = options?.pointer
        var drawingNative: UnsafeMutablePointer<CChar>?
        try check(qrace_draw(circuitNative, optionsNative, &drawingNative))
        return takeText(drawingNative)
    }

    /// Draws what 1 to 4 runs counted as one such chart, to compare them: each key has a bar of each
    /// run side by side, in the colour that the name of the run has above the chart.
    ///
    /// `options` is null, or how to draw it. On success `*svg` is text to free with
    /// `qrace_free_string`; on failure it is null.
    static func drawHistogramOfRunsSvg(runs: HistogramRuns?, options: HistogramOptions?) throws -> String? {
        defer { withExtendedLifetime(runs) {} }
        defer { withExtendedLifetime(options) {} }
        let runsNative = runs?.pointer
        let optionsNative = options?.pointer
        var svgNative: UnsafeMutablePointer<CChar>?
        try check(qrace_draw_histogram_of_runs_svg(runsNative, optionsNative, &svgNative))
        return takeText(svgNative)
    }

    /// Draws counts as the text of an SVG file: a bar for each key in the order of the keys, as
    /// high as its count. It is one `<svg>` element that needs no other file.
    ///
    /// `options` is null, or how to draw it. On success `*svg` is text to free with
    /// `qrace_free_string`; on failure it is null.
    static func drawHistogramSvg(counts: Counts?, options: HistogramOptions?) throws -> String? {
        defer { withExtendedLifetime(counts) {} }
        defer { withExtendedLifetime(options) {} }
        let countsNative = counts?.pointer
        let optionsNative = options?.pointer
        var svgNative: UnsafeMutablePointer<CChar>?
        try check(qrace_draw_histogram_svg(countsNative, optionsNative, &svgNative))
        return takeText(svgNative)
    }

    /// Draws a circuit as the text of a LaTeX file, for a paper, with in each column what `qrace_draw`
    /// has in it. It uses the package quantikz, of version 1 or later.
    ///
    /// `options` is null, or how to draw it. On success `*latex` is text to free with
    /// `qrace_free_string`; on failure it is null. An `if` on what is measured is drawn with both its
    /// sides.
    static func drawLatex(circuit: QuantumCircuit?, options: LatexOptions?) throws -> String? {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let optionsNative = options?.pointer
        var latexNative: UnsafeMutablePointer<CChar>?
        try check(qrace_draw_latex(circuitNative, optionsNative, &latexNative))
        return takeText(latexNative)
    }

    /// Makes the options a drawing has unless told otherwise: lines of at most 80 characters.
    ///
    /// On success `*options` is a handle to free with `qrace_draw_options_free`; on failure it is
    /// null.
    static func drawOptionsNew() throws -> DrawOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_draw_options_new(&optionsNative))
        return DrawOptions(optionsNative)
    }

    /// Sets the most characters a line has: a longer drawing goes on below, marked with `»` and
    /// `«`. A `fold` of -1 is for lines as long as the circuit.
    static func drawOptionsSetFold(options: DrawOptions?, fold: Int32) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let foldNative = fold
        try check(qrace_draw_options_set_fold(optionsNative, foldNative))
    }

    /// Draws a circuit as the text of an SVG file, for a page: one `<svg>` element that needs no
    /// other file, with in each column what `qrace_draw` has in it.
    ///
    /// `options` is null, or how to draw it. On success `*svg` is text to free with
    /// `qrace_free_string`; on failure it is null. An `if` on what is measured is drawn
    /// with both its sides.
    static func drawSvg(circuit: QuantumCircuit?, options: SvgOptions?) throws -> String? {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let optionsNative = options?.pointer
        var svgNative: UnsafeMutablePointer<CChar>?
        try check(qrace_draw_svg(circuitNative, optionsNative, &svgNative))
        return takeText(svgNative)
    }

    /// Makes an ansatz as `qrace_real_amplitudes` does, with an `rz` on each qubit after each layer
    /// of `ry`: `2 * (reps + 1)` parameters for each qubit.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func efficientSu2(numQubits: Int, entanglement: Entanglement, reps: Int) throws -> QuantumCircuit {
        let numQubitsNative = numQubits
        let entanglementNative = entanglement.native
        let repsNative = reps
        var circuitNative: OpaquePointer?
        try check(qrace_efficient_su2(numQubitsNative, entanglementNative, repsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*value` what an observable is expected to measure of the state a circuit leaves on the
    /// noisy qubits of the options: the mean of what each of their shots leaves, which is as close as
    /// they are many.
    ///
    /// `options` is null, or what is asked of the run. The circuit may measure and reset as it goes, and
    /// what it leaves is then the state after that. The observable is on every qubit of the circuit.
    static func estimateExpectationValue(
        circuit: QuantumCircuit?,
        observable: SparsePauliOp?,
        options: SimulationOptions?
    ) throws -> Double {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(observable) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let observableNative = observable?.pointer
        let optionsNative = options?.pointer
        var valueNative = Double()
        try check(qrace_estimate_expectation_value(circuitNative, observableNative, optionsNative, &valueNative))
        return valueNative
    }

    /// Gives the circuit on the qubits of the device, which it names as hardware qubits: `$3`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it
    /// is null. It may outlive the fitted circuit.
    static func fittedCircuitGetCircuit(fitted: FittedCircuit?) throws -> QuantumCircuit {
        defer { withExtendedLifetime(fitted) {} }
        let fittedNative = fitted?.pointer
        var circuitNative: OpaquePointer?
        try check(qrace_fitted_circuit_get_circuit(fittedNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*qubits` the qubit of the device that each qubit of the circuit is on at the end,
    /// and to `*qubit_count` how many there are. The array is the fitted circuit's, and valid until it
    /// is freed. On a failure neither is written.
    static func fittedCircuitGetFinalLayout(fitted: FittedCircuit?) throws -> [Int] {
        defer { withExtendedLifetime(fitted) {} }
        let fittedNative = fitted?.pointer
        var qubitsNative: UnsafePointer<Int>?
        var qubitCountNative = 0
        try check(qrace_fitted_circuit_get_final_layout(fittedNative, &qubitsNative, &qubitCountNative))
        return readArray(qubitsNative, qubitCountNative)
    }

    /// Writes to `*qubits` the qubit of the device that each qubit of the circuit starts on, and to
    /// `*qubit_count` how many there are. The array is the fitted circuit's, and valid until it is
    /// freed. On a failure neither is written.
    static func fittedCircuitGetInitialLayout(fitted: FittedCircuit?) throws -> [Int] {
        defer { withExtendedLifetime(fitted) {} }
        let fittedNative = fitted?.pointer
        var qubitsNative: UnsafePointer<Int>?
        var qubitCountNative = 0
        try check(qrace_fitted_circuit_get_initial_layout(fittedNative, &qubitsNative, &qubitCountNative))
        return readArray(qubitsNative, qubitCountNative)
    }

    /// Writes a program the one way the library writes OpenQASM 3: a statement a line, blocks
    /// indented by four spaces. Comments are kept. An OpenQASM 2 program is written as
    /// OpenQASM 3.
    ///
    /// On success `*formatted` is text to free with `qrace_free_string`; on failure it is null.
    static func formatQasm(qasm: String?) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        let qasmNative = try arena.copyText(qasm)
        var formattedNative: UnsafeMutablePointer<CChar>?
        try check(qrace_format_qasm(qasmNative, &formattedNative))
        return takeText(formattedNative)
    }

    /// Counts what the bits of a circuit were at the end of each shot, under the keys a simulation
    /// counts them under. The circuit is the one that ran: that of a fitted circuit.
    ///
    /// On success `*counts` is a handle to free with `qrace_counts_free`; on failure it is null. A bit
    /// that is measured into and has no values, or not as many as the others, is
    /// `QRACE_INVALID_INPUT`. A circuit that measures into a bit, or sets one, in an `if` on what it
    /// measures is `QRACE_UNSUPPORTED`.
    static func getCountsOfShots(circuit: QuantumCircuit?, measured: MeasuredBits?) throws -> Counts {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(measured) {} }
        let circuitNative = circuit?.pointer
        let measuredNative = measured?.pointer
        var countsNative: OpaquePointer?
        try check(qrace_get_counts_of_shots(circuitNative, measuredNative, &countsNative))
        return Counts(countsNative)
    }

    /// Writes to `*value` what an observable is expected to measure of the state a circuit leaves: its
    /// mean over many shots, exactly.
    ///
    /// The circuit is one that `qrace_get_statevector` takes, or one of Clifford gates alone, as `h`, `s`
    /// and `cx` are, on up to 10,000 qubits. The observable is on every qubit of the circuit.
    static func getExpectationValue(circuit: QuantumCircuit?, observable: SparsePauliOp?) throws -> Double {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(observable) {} }
        let circuitNative = circuit?.pointer
        let observableNative = observable?.pointer
        var valueNative = Double()
        try check(qrace_get_expectation_value(circuitNative, observableNative, &valueNative))
        return valueNative
    }

    /// Writes to `*value` the mean of an observable over the shots that were counted.
    ///
    /// The observable is of `I` and `Z` only, since a count says what each qubit was and nothing of
    /// its phase: one with an `X` or a `Y` is `QRACE_INVALID_INPUT`. The last character of a key is
    /// the bit of qubit 0, so qubit `i` is to be measured into bit `i`.
    static func getExpectationValueOfCounts(counts: Counts?, observable: SparsePauliOp?) throws -> Double {
        defer { withExtendedLifetime(counts) {} }
        defer { withExtendedLifetime(observable) {} }
        let countsNative = counts?.pointer
        let observableNative = observable?.pointer
        var valueNative = Double()
        try check(qrace_get_expectation_value_of_counts(countsNative, observableNative, &valueNative))
        return valueNative
    }

    /// Works out how fast the value of an observable that a circuit is expected to measure grows with
    /// each of its parameters, where the parameter `names[i]` has the value `values[i]`. Every
    /// parameter is given one.
    ///
    /// The circuit is one that `qrace_get_statevector` takes, whose gates change smoothly with its
    /// parameters: any other is `QRACE_INVALID_INPUT`. It is run once forward and once back, whatever
    /// the number of its parameters. On success `*gradient` is a handle to free with
    /// `qrace_gradient_free`; on failure it is null.
    static func getGradient(
        circuit: QuantumCircuit?,
        names: [String?],
        values: [Double],
        observable: SparsePauliOp?
    ) throws -> Gradient {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(observable) {} }
        let circuitNative = circuit?.pointer
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let nameCountNative = try getLength("name_count", [names.count])
        let valuesNative = arena.copyArray(values)
        let valueCountNative = try getLength("value_count", [values.count])
        let observableNative = observable?.pointer
        var gradientNative: OpaquePointer?
        try check(qrace_get_gradient(circuitNative, namesNative, nameCountNative, valuesNative, valueCountNative, observableNative, &gradientNative))
        return Gradient(gradientNative)
    }

    /// Gives the state a circuit leaves that neither measures nor resets a qubit it has used.
    ///
    /// On success `*statevector` is a handle to free with `qrace_statevector_free`; on failure it is
    /// null. Any other circuit is `QRACE_INVALID_INPUT`, since it leaves a different
    /// state from shot to shot, and one of more than 28 qubits is `QRACE_UNSUPPORTED`.
    static func getStatevector(circuit: QuantumCircuit?) throws -> Statevector {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var statevectorNative: OpaquePointer?
        try check(qrace_get_statevector(circuitNative, &statevectorNative))
        return Statevector(statevectorNative)
    }

    /// The version of the library that is loaded, as `2027.1.10`. It may be another than the one a
    /// program was compiled with.
    ///
    /// On success `*version` is text to free with `qrace_free_string`; on failure it is null.
    static func getVersion() throws -> String? {
        var versionNative: UnsafeMutablePointer<CChar>?
        try check(qrace_get_version(&versionNative))
        return takeText(versionNative)
    }

    /// Writes to `*values` the numbers of a gradient, in the order of the circuit's parameters, and to
    /// `*value_count` how many there are. The array is the gradient's, and valid until the gradient is
    /// freed. On a failure neither is written.
    static func gradientGetValues(gradient: Gradient?) throws -> [Double] {
        defer { withExtendedLifetime(gradient) {} }
        let gradientNative = gradient?.pointer
        var valuesNative: UnsafePointer<Double>?
        var valueCountNative = 0
        try check(qrace_gradient_get_values(gradientNative, &valuesNative, &valueCountNative))
        return readArray(valuesNative, valueCountNative)
    }

    /// Makes one step of a search: `oracle`, and then what turns the state about the one the search
    /// starts from. That is what `state_preparation` makes of qubits at 0, or every value alike if
    /// it is null.
    ///
    /// The search is the start, and then this step as many times as `qrace_optimal_num_iterations`
    /// says. A circuit that is not of gates only is `QRACE_INVALID_INPUT`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func groverOperator(oracle: QuantumCircuit?, statePreparation: QuantumCircuit?) throws -> QuantumCircuit {
        defer { withExtendedLifetime(oracle) {} }
        defer { withExtendedLifetime(statePreparation) {} }
        let oracleNative = oracle?.pointer
        let statePreparationNative = statePreparation?.pointer
        var circuitNative: OpaquePointer?
        try check(qrace_grover_operator(oracleNative, statePreparationNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Makes the circuit that turns the sign of the amplitude of each marked value, and of no
    /// other: what `qrace_grover_operator` looks for. A value is written as a key of counts is, qubit
    /// 0 last: `011`. More than 400,000 digits together are `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func groverOracle(markedStates: [String?]) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        let markedStatesNative = arena.copyArray(try markedStates.map { try arena.copyText($0) })
        let markedStateCountNative = try getLength("marked_state_count", [markedStates.count])
        var circuitNative: OpaquePointer?
        try check(qrace_grover_oracle(markedStatesNative, markedStateCountNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Makes the options a histogram has unless told otherwise: its own size, for a light page.
    ///
    /// On success `*options` is a handle to free with `qrace_histogram_options_free`; on failure it
    /// is null.
    static func histogramOptionsNew() throws -> HistogramOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_histogram_options_new(&optionsNative))
        return HistogramOptions(optionsNative)
    }

    /// Sets how many times its own size the chart is shown at: 2 for twice as large. A scale that
    /// is not above 0, or is above 1000, is refused.
    static func histogramOptionsSetScale(options: HistogramOptions?, scale: Double) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let scaleNative = scale
        try check(qrace_histogram_options_set_scale(optionsNative, scaleNative))
    }

    /// Sets whether a bar is as high as the part of the shots that had its key, and not as their
    /// count.
    static func histogramOptionsSetShouldShowProbabilities(
        options: HistogramOptions?,
        shouldShowProbabilities: Bool
    ) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let shouldShowProbabilitiesNative = shouldShowProbabilities
        try check(qrace_histogram_options_set_should_show_probabilities(optionsNative, shouldShowProbabilitiesNative))
    }

    /// Sets whether the chart is for a light page or a dark one.
    static func histogramOptionsSetTheme(options: HistogramOptions?, theme: Theme) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let themeNative = theme.native
        try check(qrace_histogram_options_set_theme(optionsNative, themeNative))
    }

    /// Adds a copy of what a run counted to the end of the list, with the name it has in the chart.
    static func histogramRunsAdd(runs: HistogramRuns?, name: String?, counts: Counts?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(runs) {} }
        defer { withExtendedLifetime(counts) {} }
        let runsNative = runs?.pointer
        let nameNative = try arena.copyText(name)
        let countsNative = counts?.pointer
        try check(qrace_histogram_runs_add(runsNative, nameNative, countsNative))
    }

    /// Makes a list of runs, empty, to be drawn in one chart.
    ///
    /// On success `*runs` is a handle to free with `qrace_histogram_runs_free`; on failure it is null.
    static func histogramRunsNew() throws -> HistogramRuns {
        var runsNative: OpaquePointer?
        try check(qrace_histogram_runs_new(&runsNative))
        return HistogramRuns(runsNative)
    }

    /// Writes to `*clbits` the bits that the instruction at `index` writes, and to `*clbit_count` how
    /// many there are. Those an `if_else` reads come before them, and one may come twice.
    ///
    /// The array is the instructions', valid until they are freed.
    static func instructionsGetClbits(instructions: Instructions?, index: Int) throws -> [Int] {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var clbitsNative: UnsafePointer<Int>?
        var clbitCountNative = 0
        try check(qrace_instructions_get_clbits(instructionsNative, indexNative, &clbitsNative, &clbitCountNative))
        return readArray(clbitsNative, clbitCountNative)
    }

    /// Writes to `*clbits` the bits that the `if_else` at `index` is decided by, and to `*clbit_count`
    /// how many there are: none for any other instruction.
    ///
    /// The array is the instructions', valid until they are freed.
    static func instructionsGetConditionClbits(instructions: Instructions?, index: Int) throws -> [Int] {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var clbitsNative: UnsafePointer<Int>?
        var clbitCountNative = 0
        try check(qrace_instructions_get_condition_clbits(instructionsNative, indexNative, &clbitsNative, &clbitCountNative))
        return readArray(clbitsNative, clbitCountNative)
    }

    /// Writes to `*values` the numbers for which the `if_else` at `index` does its first block, and to
    /// `*value_count` how many there are. The first of the bits that decide is the lowest bit of a
    /// number. For any other number the `else` is done.
    ///
    /// The array is the instructions', valid until they are freed.
    static func instructionsGetConditionValues(instructions: Instructions?, index: Int) throws -> [UInt64] {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var valuesNative: UnsafePointer<UInt64>?
        var valueCountNative = 0
        try check(qrace_instructions_get_condition_values(instructionsNative, indexNative, &valuesNative, &valueCountNative))
        return readArray(valuesNative, valueCountNative)
    }

    /// Writes to `*count` how many instructions there are.
    static func instructionsGetCount(instructions: Instructions?) throws -> Int {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        var countNative = Int()
        try check(qrace_instructions_get_count(instructionsNative, &countNative))
        return countNative
    }

    /// Gives what the `if_else` at `index` does if its condition does not hold: no instructions for one
    /// without an `else`, or for one that is no `if_else`.
    ///
    /// On success `*block` is a handle of its own, to free with `qrace_instructions_free`; on failure it
    /// is null.
    static func instructionsGetElseBlock(instructions: Instructions?, index: Int) throws -> Instructions {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var blockNative: OpaquePointer?
        try check(qrace_instructions_get_else_block(instructionsNative, indexNative, &blockNative))
        return Instructions(blockNative)
    }

    /// Gives what the `if_else` at `index` does if its condition holds: no instructions for one that is
    /// no `if_else`.
    ///
    /// On success `*block` is a handle of its own, to free with `qrace_instructions_free`; on failure it
    /// is null.
    static func instructionsGetIfBlock(instructions: Instructions?, index: Int) throws -> Instructions {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var blockNative: OpaquePointer?
        try check(qrace_instructions_get_if_block(instructionsNative, indexNative, &blockNative))
        return Instructions(blockNative)
    }

    /// Writes to `*name` what the instruction at `index` is called: the name of a gate, or `gphase`,
    /// `measure`, `reset`, `barrier`, `delay`, `set_bit` or `if_else`.
    ///
    /// It is zero-terminated text the instructions own, valid until they are freed.
    static func instructionsGetName(instructions: Instructions?, index: Int) throws -> String? {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var nameNative: UnsafePointer<CChar>?
        try check(qrace_instructions_get_name(instructionsNative, indexNative, &nameNative))
        return readText(nameNative)
    }

    /// Writes to `*params` the numbers of the instruction at `index`, and to `*param_count` how many
    /// there are: the angles of a gate or a phase in radians, the seconds of a delay, or the 0 or 1 that
    /// `set_bit` gives a bit.
    ///
    /// The array is the instructions', valid until they are freed.
    static func instructionsGetParams(instructions: Instructions?, index: Int) throws -> [Double] {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var paramsNative: UnsafePointer<Double>?
        var paramCountNative = 0
        try check(qrace_instructions_get_params(instructionsNative, indexNative, &paramsNative, &paramCountNative))
        return readArray(paramsNative, paramCountNative)
    }

    /// Writes to `*qubits` the qubits that the instruction at `index` is on, and to `*qubit_count` how
    /// many there are. The controls of a gate come first, and one of an `if_else` may come twice.
    ///
    /// The array is the instructions', valid until they are freed.
    static func instructionsGetQubits(instructions: Instructions?, index: Int) throws -> [Int] {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        let indexNative = index
        var qubitsNative: UnsafePointer<Int>?
        var qubitCountNative = 0
        try check(qrace_instructions_get_qubits(instructionsNative, indexNative, &qubitsNative, &qubitCountNative))
        return readArray(qubitsNative, qubitCountNative)
    }

    /// Asks the backend to cancel the job.
    static func jobCancel(job: Job?) throws {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        try check(qrace_job_cancel(jobNative))
    }

    /// Writes to `*info` how the job was measured.
    static func jobDataGetInfo(data: JobData?) throws -> JobDataInfo {
        defer { withExtendedLifetime(data) {} }
        let dataNative = data?.pointer
        var infoNative = CQrace.QraceJobDataInfo()
        try check(qrace_job_data_get_info(dataNative, &infoNative))
        return JobDataInfo.read(infoNative)
    }

    /// Writes to `*measurement` what the measurement at `index`, from 0, was of. Those of the first
    /// circuit come first, in the order they were made.
    static func jobDataGetMeasurement(data: JobData?, index: Int) throws -> Measurement {
        defer { withExtendedLifetime(data) {} }
        let dataNative = data?.pointer
        let indexNative = index
        var measurementNative = CQrace.QraceMeasurement()
        try check(qrace_job_data_get_measurement(dataNative, indexNative, &measurementNative))
        return Measurement.read(measurementNative)
    }

    /// Gives the points of the measurement at `index`, from 0: one for each shot, or only their mean;
    /// at `QRACE_MEAS_RAW`, the signal at each nanosecond.
    ///
    /// `*points` is an array of the data's, of `*point_count` points: do not free it. It is valid until
    /// the data are freed.
    static func jobDataGetPoints(data: JobData?, index: Int) throws -> [Complex] {
        defer { withExtendedLifetime(data) {} }
        let dataNative = data?.pointer
        let indexNative = index
        var pointsNative: UnsafePointer<CQrace.QraceComplex>?
        var pointCountNative = 0
        try check(qrace_job_data_get_points(dataNative, indexNative, &pointsNative, &pointCountNative))
        return readArray(pointsNative, pointCountNative).map { Complex.read($0) }
    }

    /// Reads a file that `qrace_job_save_data` wrote.
    ///
    /// On success `*data` is a handle to free with `qrace_job_data_free`; on failure it is null.
    static func jobDataRead(path: String?) throws -> JobData {
        let arena = Arena()
        defer { arena.free() }
        let pathNative = try arena.copyText(path)
        var dataNative: OpaquePointer?
        try check(qrace_job_data_read(pathNative, &dataNative))
        return JobData(dataNative)
    }

    /// Waits until the job has ended, and gets all that it measured: also at `QRACE_MEAS_CLASSIFIED`,
    /// the points that the bits were worked out from.
    ///
    /// On success `*data` is a handle to free with `qrace_job_data_free`; on failure it is null.
    static func jobGetData(job: Job?) throws -> JobData {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        var dataNative: OpaquePointer?
        try check(qrace_job_get_data(jobNative, &dataNative))
        return JobData(dataNative)
    }

    /// Writes to `*job_id` the id that the server knows the job by, for `qrace_provider_get_job`.
    ///
    /// It is zero-terminated text the job owns: do not free it. It is valid until the job is freed.
    static func jobGetId(job: Job?) throws -> String? {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        var jobIdNative: UnsafePointer<CChar>?
        try check(qrace_job_get_id(jobNative, &jobIdNative))
        return readText(jobIdNative)
    }

    /// Waits until the job has ended, and gives what its circuits measured. A job that failed or was
    /// cancelled is refused with the reason.
    ///
    /// On success `*result` is a handle to free with `qrace_job_result_free`; on failure it is null.
    static func jobGetResult(job: Job?) throws -> JobResult {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        var resultNative: OpaquePointer?
        try check(qrace_job_get_result(jobNative, &resultNative))
        return JobResult(resultNative)
    }

    /// Asks the server how far the job is, and writes it to `*job_status`.
    static func jobGetStatus(job: Job?) throws -> JobStatus {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        var jobStatusNative = CQrace.QraceJobStatus(rawValue: 0)
        try check(qrace_job_get_status(jobNative, &jobStatusNative))
        return JobStatus.read(jobStatusNative)
    }

    /// Writes to `*count` how many circuits the job had.
    static func jobResultGetCircuitCount(result: JobResult?) throws -> Int {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var countNative = Int()
        try check(qrace_job_result_get_circuit_count(resultNative, &countNative))
        return countNative
    }

    /// Gives how many shots gave each value of the bits of the circuit at `index`, from 0. There are
    /// counts at `QRACE_MEAS_CLASSIFIED` only.
    ///
    /// On success `*counts` is a handle to free with `qrace_counts_free`; on failure it is null.
    static func jobResultGetCounts(result: JobResult?, index: Int) throws -> Counts {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        let indexNative = index
        var countsNative: OpaquePointer?
        try check(qrace_job_result_get_counts(resultNative, indexNative, &countsNative))
        return Counts(countsNative)
    }

    /// Writes to `*meas_level` how far the backend worked out what it measured.
    static func jobResultGetMeasLevel(result: JobResult?) throws -> MeasLevel {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var measLevelNative = CQrace.QraceMeasLevel(rawValue: 0)
        try check(qrace_job_result_get_meas_level(resultNative, &measLevelNative))
        return MeasLevel.read(measLevelNative)
    }

    /// Writes to `*count` how many bits of the circuit at `index`, from 0, have points: those that it
    /// measured. There are points at `QRACE_MEAS_KERNELED` and at `QRACE_MEAS_RAW` only.
    static func jobResultGetMeasuredBitCount(result: JobResult?, index: Int) throws -> Int {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        let indexNative = index
        var countNative = Int()
        try check(qrace_job_result_get_measured_bit_count(resultNative, indexNative, &countNative))
        return countNative
    }

    /// Gives the value of the bits of each shot of the circuit at `index`, from 0, as a line of text
    /// for each, in the order the shots were run. They are at `QRACE_MEAS_CLASSIFIED` only.
    ///
    /// On success `*memory` is text to free with `qrace_free_string`; on failure it is null.
    static func jobResultGetMemory(result: JobResult?, index: Int) throws -> String? {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        let indexNative = index
        var memoryNative: UnsafeMutablePointer<CChar>?
        try check(qrace_job_result_get_memory(resultNative, indexNative, &memoryNative))
        return takeText(memoryNative)
    }

    /// Gives the points of a measured bit of the circuit at `index`, both from 0, the lowest bit first:
    /// at `QRACE_MEAS_KERNELED` a point for each shot, or only their mean; at `QRACE_MEAS_RAW` the
    /// signal at each nanosecond.
    ///
    /// `*points` is an array of the result's, of `*point_count` points: do not free it. It is valid
    /// until the result is freed.
    static func jobResultGetPoints(result: JobResult?, index: Int, measuredBit: Int) throws -> [Complex] {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        let indexNative = index
        let measuredBitNative = measuredBit
        var pointsNative: UnsafePointer<CQrace.QraceComplex>?
        var pointCountNative = 0
        try check(qrace_job_result_get_points(resultNative, indexNative, measuredBitNative, &pointsNative, &pointCountNative))
        return readArray(pointsNative, pointCountNative).map { Complex.read($0) }
    }

    /// Writes to `*shots` how many times each circuit was run.
    static func jobResultGetShots(result: JobResult?) throws -> UInt64 {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var shotsNative = UInt64()
        try check(qrace_job_result_get_shots(resultNative, &shotsNative))
        return shotsNative
    }

    /// Waits until the job has ended, and saves the file of all that it measured, over any file at
    /// `path`. It is a `.npz` file, which `qrace_job_data_read` reads, and so does numpy.
    static func jobSaveData(job: Job?, path: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        let pathNative = try arena.copyText(path)
        try check(qrace_job_save_data(jobNative, pathNative))
    }

    /// Waits until the job has ended, or for `timeout` seconds, and writes to `*job_status` how far it
    /// is then. A job that has not ended is no failure: it may be waited for again.
    static func jobWait(job: Job?, timeout: Double) throws -> JobStatus {
        defer { withExtendedLifetime(job) {} }
        let jobNative = job?.pointer
        let timeoutNative = timeout
        var jobStatusNative = CQrace.QraceJobStatus(rawValue: 0)
        try check(qrace_job_wait(jobNative, timeoutNative, &jobStatusNative))
        return JobStatus.read(jobStatusNative)
    }

    /// Makes the options a LaTeX drawing has unless told otherwise: rows of at most 25 columns.
    ///
    /// On success `*options` is a handle to free with `qrace_latex_options_free`; on failure it is
    /// null.
    static func latexOptionsNew() throws -> LatexOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_latex_options_new(&optionsNative))
        return LatexOptions(optionsNative)
    }

    /// Sets the most columns of the circuit a row has: a longer drawing goes on in a row below,
    /// marked with `…`. A `fold` of -1 is for one row as long as the circuit.
    static func latexOptionsSetFold(options: LatexOptions?, fold: Int32) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let foldNative = fold
        try check(qrace_latex_options_set_fold(optionsNative, foldNative))
    }

    /// Makes measured bits with no bit in them.
    ///
    /// On success `*measured` is a handle to free with `qrace_measured_bits_free`; on failure it
    /// is null.
    static func measuredBitsNew() throws -> MeasuredBits {
        var measuredNative: OpaquePointer?
        try check(qrace_measured_bits_new(&measuredNative))
        return MeasuredBits(measuredNative)
    }

    /// Sets what a bit was measured as: under its name, `c[0]`, a 0 or a 1 for every measurement into
    /// it, shot by shot, as qrace-control gives it. The bits take a copy.
    static func measuredBitsSet(measured: MeasuredBits?, name: String?, values: [Double]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(measured) {} }
        let measuredNative = measured?.pointer
        let nameNative = try arena.copyText(name)
        let valuesNative = arena.copyArray(values)
        let valueCountNative = try getLength("value_count", [values.count])
        try check(qrace_measured_bits_set(measuredNative, nameNative, valuesNative, valueCountNative))
    }

    /// Gives the state after the measurement, as one of its own.
    ///
    /// On success `*statevector` is a handle to free with `qrace_statevector_free`, which may outlive the
    /// measured state; on failure it is null.
    static func measuredStateGetStatevector(measured: MeasuredState?) throws -> Statevector {
        defer { withExtendedLifetime(measured) {} }
        let measuredNative = measured?.pointer
        var statevectorNative: OpaquePointer?
        try check(qrace_measured_state_get_statevector(measuredNative, &statevectorNative))
        return Statevector(statevectorNative)
    }

    /// Gives what the qubits were, as text to free with `qrace_free_string`: the first that was measured is
    /// the last character. On failure `*value` is null.
    static func measuredStateGetValue(measured: MeasuredState?) throws -> String? {
        defer { withExtendedLifetime(measured) {} }
        let measuredNative = measured?.pointer
        var valueNative: UnsafeMutablePointer<CChar>?
        try check(qrace_measured_state_get_value(measuredNative, &valueNative))
        return takeText(valueNative)
    }

    /// Makes the circuit that multiplies two numbers: `product` becomes `a * b`, and `a` and `b`
    /// stay.
    ///
    /// The registers are `a` and `b`, of `num_state_qubits` each with the lowest bit first, then
    /// `product`, twice as long, and `helper`, one qubit. The last two have to be 0, and `helper`
    /// is 0 again after. More than 128 qubits a number are `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func multiplier(numStateQubits: Int) throws -> QuantumCircuit {
        let numStateQubitsNative = numStateQubits
        var circuitNative: OpaquePointer?
        try check(qrace_multiplier(numStateQubitsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Gives some gates or qubits noise of their own, in place of that of the model. Of several that fit,
    /// the one added last counts.
    ///
    /// `gate` is the name of the gates it is for, such as `cx`, or null for every gate and for qubits
    /// that wait or are read. It is for every qubit if `qubit_count` is 0, for that qubit if it is 1, and
    /// for the gates on exactly those qubits if it is more. The model takes a copy of `local`, which has
    /// no local noise of its own.
    static func noiseModelAddLocal(noise: NoiseModel?, gate: String?, qubits: [Int], local: NoiseModel?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(noise) {} }
        defer { withExtendedLifetime(local) {} }
        let noiseNative = noise?.pointer
        let gateNative = try arena.copyText(gate)
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let localNative = local?.pointer
        try check(qrace_noise_model_add_local(noiseNative, gateNative, qubitsNative, qubitCountNative, localNative))
    }

    /// Makes a noise model without noise, to set the noise of.
    ///
    /// On success `*noise` is a handle to free with `qrace_noise_model_free`; on failure it is null.
    static func noiseModelNew() throws -> NoiseModel {
        var noiseNative: OpaquePointer?
        try check(qrace_noise_model_new(&noiseNative))
        return NoiseModel(noiseNative)
    }

    /// Sets the chance that a gate flips a qubit it is on: an X after it.
    static func noiseModelSetBitFlip(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_bit_flip(noiseNative, chanceNative))
    }

    /// Sets the chance that a gate on one qubit is followed by an X, a Y or a Z, each as likely.
    static func noiseModelSetDepolarizing(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_depolarizing(noiseNative, chanceNative))
    }

    /// Sets the chance that a gate on two qubits is followed by an error on the pair: an X, a Y, a Z or
    /// nothing on each, and not nothing on both. Each of these 15 is as likely.
    static func noiseModelSetDepolarizingPair(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_depolarizing_pair(noiseNative, chanceNative))
    }

    /// Sets the same chance as `qrace_noise_model_set_depolarizing` for a gate on two qubits or more,
    /// for each of its qubits.
    static func noiseModelSetDepolarizingTwoQubit(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_depolarizing_two_qubit(noiseNative, chanceNative))
    }

    /// Sets the chance that a gate flips the phase of a qubit it is on: a Z after it.
    static func noiseModelSetPhaseFlip(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_phase_flip(noiseNative, chanceNative))
    }

    /// Sets the chance that a qubit at 0 is read as 1.
    static func noiseModelSetReadout0As1(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_readout_0_as_1(noiseNative, chanceNative))
    }

    /// Sets the chance that a qubit at 1 is read as 0.
    static func noiseModelSetReadout1As0(noise: NoiseModel?, chance: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let chanceNative = chance
        try check(qrace_noise_model_set_readout_1_as_0(noiseNative, chanceNative))
    }

    /// Sets how a qubit loses its state as time passes, during a `delay` and during each gate. All
    /// three times are in seconds.
    ///
    /// `t1` is how long a qubit at 1 takes to have fallen to 0 with a chance of 63%, `t2` how long
    /// the phase between 0 and 1 takes to fade to 37%, at most twice `t1`, and `gate_seconds` how
    /// long a gate lasts, 0 for gates that take no time. A qubit keeps its state unless this is set.
    static func noiseModelSetRelaxation(noise: NoiseModel?, t1: Double, t2: Double, gateSeconds: Double) throws {
        defer { withExtendedLifetime(noise) {} }
        let noiseNative = noise?.pointer
        let t1Native = t1
        let t2Native = t2
        let gateSecondsNative = gateSeconds
        try check(qrace_noise_model_set_relaxation(noiseNative, t1Native, t2Native, gateSecondsNative))
    }

    /// Writes to `*num_iterations` how many steps of a search make a marked value most likely to be
    /// measured, where `num_solutions` of the values of `num_qubits` qubits are marked and the
    /// search starts from every value alike. More steps than this make it less likely again.
    ///
    /// More than 52 qubits are `QRACE_UNSUPPORTED`.
    static func optimalNumIterations(numSolutions: UInt64, numQubits: Int) throws -> UInt32 {
        let numSolutionsNative = numSolutions
        let numQubitsNative = numQubits
        var numIterationsNative = UInt32()
        try check(qrace_optimal_num_iterations(numSolutionsNative, numQubitsNative, &numIterationsNative))
        return numIterationsNative
    }

    /// Makes the circuit that estimates the phase of `unitary`, on qubits in a state that it turns
    /// by a part `φ` of a whole turn and changes in no other way.
    ///
    /// The first `num_evaluation_qubits` qubits are measured afterwards: the number they make,
    /// divided by `2^num_evaluation_qubits`, is `φ`, or most likely one of the two nearest to it.
    /// The qubits of `unitary` follow them. More than 30 evaluation qubits are `QRACE_INVALID_INPUT`,
    /// and so is a `unitary` that is not of gates only. More than 900,000 gates of it are
    /// `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func phaseEstimation(numEvaluationQubits: Int, unitary: QuantumCircuit?) throws -> QuantumCircuit {
        defer { withExtendedLifetime(unitary) {} }
        let numEvaluationQubitsNative = numEvaluationQubits
        let unitaryNative = unitary?.pointer
        var circuitNative: OpaquePointer?
        try check(qrace_phase_estimation(numEvaluationQubitsNative, unitaryNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Makes the circuit that gives qubits at 0 a state. `amplitudes` has an amplitude for each
    /// value of the qubits, as `qrace_statevector_get_amplitudes` gives them.
    ///
    /// The squares of their sizes add up to 1, or they are `QRACE_INVALID_INPUT`. A state of more
    /// than 16 qubits is `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func prepareState(amplitudes: [Complex]) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        let amplitudesNative = arena.copyArray(try amplitudes.map { try $0.makeNative(arena) })
        let amplitudeCountNative = try getLength("amplitude_count", [amplitudes.count])
        var circuitNative: OpaquePointer?
        try check(qrace_prepare_state(amplitudesNative, amplitudeCountNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*count` how many projects there are.
    static func projectsGetCount(projects: Projects?) throws -> Int {
        defer { withExtendedLifetime(projects) {} }
        let projectsNative = projects?.pointer
        var countNative = Int()
        try check(qrace_projects_get_count(projectsNative, &countNative))
        return countNative
    }

    /// Writes to `*project` the project at `index`, from 0.
    static func projectsGetProject(projects: Projects?, index: Int) throws -> Project {
        defer { withExtendedLifetime(projects) {} }
        let projectsNative = projects?.pointer
        let indexNative = index
        var projectNative = CQrace.QraceProject()
        try check(qrace_projects_get_project(projectsNative, indexNative, &projectNative))
        return Project.read(projectNative)
    }

    /// Asks the administrators of the cloud for `qpu_seconds` more for a project, for a reason that they
    /// read. Their answer is in `qrace_provider_get_requests`, once they have decided. The token must be
    /// for no project.
    ///
    /// On success `*request_id` is the id of the request, text to free with `qrace_free_string`; on
    /// failure it is null.
    static func providerCreateTimeRequest(
        provider: Provider?,
        projectId: String?,
        qpuSeconds: Double,
        reason: String?
    ) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        let projectIdNative = try arena.copyText(projectId)
        let qpuSecondsNative = qpuSeconds
        let reasonNative = try arena.copyText(reason)
        var requestIdNative: UnsafeMutablePointer<CChar>?
        try check(qrace_provider_create_time_request(providerNative, projectIdNative, qpuSecondsNative, reasonNative, &requestIdNative))
        return takeText(requestIdNative)
    }

    /// Asks the server for the quantum computer of a name.
    ///
    /// On success `*backend` is a handle to free with `qrace_backend_free`; on failure it is null.
    static func providerGetBackend(provider: Provider?, name: String?) throws -> Backend {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        let nameNative = try arena.copyText(name)
        var backendNative: OpaquePointer?
        try check(qrace_provider_get_backend(providerNative, nameNative, &backendNative))
        return Backend(backendNative)
    }

    /// Asks the server for the quantum computers it knows, those that are offline too.
    ///
    /// On success `*backends` is a handle to free with `qrace_backends_free`; on failure it is null.
    static func providerGetBackends(provider: Provider?) throws -> Backends {
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        var backendsNative: OpaquePointer?
        try check(qrace_provider_get_backends(providerNative, &backendsNative))
        return Backends(backendsNative)
    }

    /// Gives the same runner as a provider for one of the client's own users: the jobs that it sends and
    /// finds are that user's alone. It is for a program that sends jobs for others, as a server does.
    /// `provider` must have been made with a key.
    ///
    /// On success `*user_provider` is a handle to free with `qrace_provider_free`; on failure it is null.
    static func providerGetForUser(provider: Provider?, user: String?) throws -> Provider {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        let userNative = try arena.copyText(user)
        var userProviderNative: OpaquePointer?
        try check(qrace_provider_get_for_user(providerNative, userNative, &userProviderNative))
        return Provider(userProviderNative)
    }

    /// Asks the server for a job that was sent before, by its id, from this program or another. The
    /// bits of its counts are in one register, as the server does not know the names of others.
    ///
    /// On success `*job` is a handle to free with `qrace_job_free`; on failure it is null.
    static func providerGetJob(provider: Provider?, jobId: String?) throws -> Job {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        let jobIdNative = try arena.copyText(jobId)
        var jobNative: OpaquePointer?
        try check(qrace_provider_get_job(providerNative, jobIdNative, &jobNative))
        return Job(jobNative)
    }

    /// Asks the cloud for the projects of the token's user, by name. The token must be for no project.
    ///
    /// On success `*projects` is a handle to free with `qrace_projects_free`; on failure it is null.
    static func providerGetProjects(provider: Provider?) throws -> Projects {
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        var projectsNative: OpaquePointer?
        try check(qrace_provider_get_projects(providerNative, &projectsNative))
        return Projects(projectsNative)
    }

    /// Asks the cloud for what the token's user asked for, the newest first, with the answers. The token
    /// must be for no project.
    ///
    /// On success `*requests` is a handle to free with `qrace_requests_free`; on failure it is null.
    static func providerGetRequests(provider: Provider?) throws -> Requests {
        defer { withExtendedLifetime(provider) {} }
        let providerNative = provider?.pointer
        var requestsNative: OpaquePointer?
        try check(qrace_provider_get_requests(providerNative, &requestsNative))
        return Requests(requestsNative)
    }

    /// Makes a provider of the cloud at `url`, such as `https://cloud.example.com/api/v1`. `token` is one
    /// that its page Tokens gave. Nothing is sent yet.
    ///
    /// On success `*provider` is a handle to free with `qrace_provider_free`; on failure it is null.
    static func providerNew(url: String?, token: String?) throws -> Provider {
        let arena = Arena()
        defer { arena.free() }
        let urlNative = try arena.copyText(url)
        let tokenNative = try arena.copyText(token)
        var providerNative: OpaquePointer?
        try check(qrace_provider_new(urlNative, tokenNative, &providerNative))
        return Provider(providerNative)
    }

    /// Makes a provider of the runner at `url`, such as `http://192.168.1.20:8010`, with no cloud in
    /// between. The admin of the runner must have registered the public key of `client`; `key_file`
    /// is the path of the PEM file of its private key: RSA, of 3072 to 4096 bits, without a password,
    /// that not every user of this computer can read. The key signs each request and is never sent.
    /// Nothing is sent yet.
    ///
    /// On success `*provider` is a handle to free with `qrace_provider_free`; on failure it is null.
    static func providerNewWithKey(url: String?, client: String?, keyFile: String?) throws -> Provider {
        let arena = Arena()
        defer { arena.free() }
        let urlNative = try arena.copyText(url)
        let clientNative = try arena.copyText(client)
        let keyFileNative = try arena.copyText(keyFile)
        var providerNative: OpaquePointer?
        try check(qrace_provider_new_with_key(urlNative, clientNative, keyFileNative, &providerNative))
        return Provider(providerNative)
    }

    /// Makes the ansatz of QAOA for a cost to make the least: every value alike, and then `reps`
    /// times the evolution under the cost, `e^(-i·gamma·C)`, and an `rx(2·beta)` on each qubit.
    ///
    /// Its parameters are `beta_0`, `beta_1` and on, and then `gamma_0` and on. The strings of a
    /// cost that do not commute are done one after the other. An ansatz of more than 100,000 gates
    /// is `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func qaoaAnsatz(costOperator: SparsePauliOp?, reps: Int) throws -> QuantumCircuit {
        defer { withExtendedLifetime(costOperator) {} }
        let costOperatorNative = costOperator?.pointer
        let repsNative = reps
        var circuitNative: OpaquePointer?
        try check(qrace_qaoa_ansatz(costOperatorNative, repsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Makes the Fourier transform of a state of `num_qubits` qubits: the amplitude of each number
    /// `y` becomes the sum of `e^(2πi·x·y/N)/√N` times the amplitude of `x`, over all `N` numbers
    /// `x`. Its inverse undoes it. More than 1024 qubits are `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func qft(numQubits: Int) throws -> QuantumCircuit {
        let numQubitsNative = numQubits
        var circuitNative: OpaquePointer?
        try check(qrace_qft(numQubitsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Adds `size` bits under a name. They are numbered after the bits there are.
    static func quantumCircuitAddClassicalRegister(circuit: QuantumCircuit?, size: Int, name: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let sizeNative = size
        let nameNative = try arena.copyText(name)
        try check(qrace_quantum_circuit_add_classical_register(circuitNative, sizeNative, nameNative))
    }

    /// Adds `size` qubits under a name. They are numbered after the qubits there are.
    static func quantumCircuitAddQuantumRegister(circuit: QuantumCircuit?, size: Int, name: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let sizeNative = size
        let nameNative = try arena.copyText(name)
        try check(qrace_quantum_circuit_add_quantum_register(circuitNative, sizeNative, nameNative))
    }

    /// Applies a gate by its name: `U`, a gate of `stdgates.inc`, or one the program defines. It is
    /// what the `h`, `cx` and `rz` of a wrapper call.
    ///
    /// `params` are the angles of the gate, in radians, and `qubits` what it is on, in Qiskit's
    /// order: controls before targets. `rz` is `("rz", &phi, 1, &qubit, 1)`.
    static func quantumCircuitAppend(circuit: QuantumCircuit?, name: String?, params: [Double], qubits: [Int]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let nameNative = try arena.copyText(name)
        let paramsNative = arena.copyArray(params)
        let paramCountNative = try getLength("param_count", [params.count])
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        try check(qrace_quantum_circuit_append(circuitNative, nameNative, paramsNative, paramCountNative, qubitsNative, qubitCountNative))
    }

    /// Applies a gate by its name, with angles written as OpenQASM 3 writes them: `theta`, or
    /// `2 * theta + pi / 2`.
    ///
    /// A name in `params` that the program does not have is a new parameter of the circuit, for
    /// `qrace_quantum_circuit_assign_parameters` to give a value.
    static func quantumCircuitAppendExpressions(
        circuit: QuantumCircuit?,
        name: String?,
        params: [String?],
        qubits: [Int]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let nameNative = try arena.copyText(name)
        let paramsNative = arena.copyArray(try params.map { try arena.copyText($0) })
        let paramCountNative = try getLength("param_count", [params.count])
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        try check(qrace_quantum_circuit_append_expressions(circuitNative, nameNative, paramsNative, paramCountNative, qubitsNative, qubitCountNative))
    }

    /// Makes the circuit with parameters given values: `values[i]` is for the parameter
    /// `names[i]`. The parameters it is not given stay parameters, and `circuit` is not changed.
    ///
    /// An integer is given as a whole number, and a `bool` or a `bit` as 0 or 1. On success
    /// `*assigned` is a handle to free with `qrace_quantum_circuit_free`; on failure it is null. A
    /// name that is no parameter of the circuit is `QRACE_INVALID_INPUT`, and so are names and values
    /// that are not as many.
    static func quantumCircuitAssignParameters(
        circuit: QuantumCircuit?,
        names: [String?],
        values: [Double]
    ) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let nameCountNative = try getLength("name_count", [names.count])
        let valuesNative = arena.copyArray(values)
        let valueCountNative = try getLength("value_count", [values.count])
        var assignedNative: OpaquePointer?
        try check(qrace_quantum_circuit_assign_parameters(circuitNative, namesNative, nameCountNative, valuesNative, valueCountNative, &assignedNative))
        return QuantumCircuit(assignedNative)
    }

    /// Keeps what is before it on these qubits apart from what is after it, in a drawing and when
    /// gates are merged. With no qubits, `qubit_count` 0, it is on all of them.
    static func quantumCircuitBarrier(circuit: QuantumCircuit?, qubits: [Int]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        try check(qrace_quantum_circuit_barrier(circuitNative, qubitsNative, qubitCountNative))
    }

    /// Makes a circuit with another after it: qubit `n` of `other` is `qubits[n]` of `circuit`, and
    /// bit `n` is `clbits[n]`. With no qubits given they are the first of `circuit`, and so with the
    /// bits.
    ///
    /// `circuit` keeps its program and its parameters. `other` is written as the instructions it
    /// comes to, so its parameters need values. On success `*composed` is a handle to free with
    /// `qrace_quantum_circuit_free`; on failure it is null. A `circuit` that defines a gate of
    /// `stdgates.inc` itself is `QRACE_UNSUPPORTED`, and one with an `end` is `QRACE_INVALID_INPUT`.
    static func quantumCircuitCompose(
        circuit: QuantumCircuit?,
        other: QuantumCircuit?,
        qubits: [Int],
        clbits: [Int]
    ) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(other) {} }
        let circuitNative = circuit?.pointer
        let otherNative = other?.pointer
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let clbitsNative = arena.copyArray(clbits)
        let clbitCountNative = try getLength("clbit_count", [clbits.count])
        var composedNative: OpaquePointer?
        try check(qrace_quantum_circuit_compose(circuitNative, otherNative, qubitsNative, qubitCountNative, clbitsNative, clbitCountNative, &composedNative))
        return QuantumCircuit(composedNative)
    }

    /// Makes the circuit that does what another does where `num_ctrl_qubits` more qubits are all 1.
    /// They are its first qubits, in a register `control`. A circuit that measures, resets, sets a
    /// bit or has an `if` or a `switch` on a bit is `QRACE_INVALID_INPUT`.
    ///
    /// On success `*controlled` is a handle to free with `qrace_quantum_circuit_free`; on failure it
    /// is null.
    static func quantumCircuitControl(circuit: QuantumCircuit?, numCtrlQubits: Int) throws -> QuantumCircuit {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let numCtrlQubitsNative = numCtrlQubits
        var controlledNative: OpaquePointer?
        try check(qrace_quantum_circuit_control(circuitNative, numCtrlQubitsNative, &controlledNative))
        return QuantumCircuit(controlledNative)
    }

    /// Makes a circuit that is the same as another, and apart from it: a change to one is no change
    /// to the other. One may then be simulated on a thread while the other is added to.
    ///
    /// On success `*copy` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func quantumCircuitCopy(circuit: QuantumCircuit?) throws -> QuantumCircuit {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var copyNative: OpaquePointer?
        try check(qrace_quantum_circuit_copy(circuitNative, &copyNative))
        return QuantumCircuit(copyNative)
    }

    /// Gives how many of each operation the circuit has, by name: 1 for the key `cx`, 2 for
    /// `measure`. A barrier is counted too. The circuit is evaluated for it.
    ///
    /// On success `*counts` is a handle to read as the counts of a simulation are and to free with
    /// `qrace_counts_free`; on failure it is null.
    static func quantumCircuitCountOps(circuit: QuantumCircuit?) throws -> Counts {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var countsNative: OpaquePointer?
        try check(qrace_quantum_circuit_count_ops(circuitNative, &countsNative))
        return Counts(countsNative)
    }

    /// Makes these qubits wait for a duration in a unit: `ns`, `us`, `ms` or `s`. With no qubits,
    /// `qubit_count` 0, all of them wait. A duration below 0, or one that is no number, is refused.
    static func quantumCircuitDelay(circuit: QuantumCircuit?, duration: Double, qubits: [Int], unit: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let durationNative = duration
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let unitNative = try arena.copyText(unit)
        try check(qrace_quantum_circuit_delay(circuitNative, durationNative, qubitsNative, qubitCountNative, unitNative))
    }

    /// Writes to `*depth` how many steps the circuit takes if operations on different qubits are
    /// done at once: the longest row of operations that each wait for the one before. A barrier is
    /// no step.
    ///
    /// The circuit is evaluated for it, so a circuit that cannot be is refused as it is when it is
    /// drawn.
    static func quantumCircuitDepth(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var depthNative = Int()
        try check(qrace_quantum_circuit_depth(circuitNative, &depthNative))
        return depthNative
    }

    /// Reads the circuit an OpenQASM 3 program is. All of the program is kept. An OpenQASM 2 program
    /// is read too, converted first as `qrace_convert_qasm2` converts one.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func quantumCircuitFromQasm(qasm: String?) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        let qasmNative = try arena.copyText(qasm)
        var circuitNative: OpaquePointer?
        try check(qrace_quantum_circuit_from_qasm(qasmNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Reads the circuit of an OpenQASM 3 program in a file. A file the program includes is read
    /// from beside it, and its statements are part of the circuit.
    ///
    /// `path` is where the file is, as UTF-8 text. On success `*circuit` is a handle to free with
    /// `qrace_quantum_circuit_free`; on failure it is null. A mistake in an included file is at the
    /// line and column of the `include`, and its message names the file and the place in it. A
    /// program that holds a zero byte, where a text of C ends, is refused.
    static func quantumCircuitFromQasmFile(path: String?) throws -> QuantumCircuit {
        let arena = Arena()
        defer { arena.free() }
        let pathNative = try arena.copyText(path)
        var circuitNative: OpaquePointer?
        try check(qrace_quantum_circuit_from_qasm_file(pathNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*creg` the classical register at `index`, from 0. The registers are in the order
    /// of their bits.
    static func quantumCircuitGetCreg(circuit: QuantumCircuit?, index: Int) throws -> Register {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let indexNative = index
        var cregNative = CQrace.QraceRegister()
        try check(qrace_quantum_circuit_get_creg(circuitNative, indexNative, &cregNative))
        return Register.read(cregNative)
    }

    /// Writes to `*count` how many classical registers the circuit has.
    static func quantumCircuitGetCregCount(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var countNative = Int()
        try check(qrace_quantum_circuit_get_creg_count(circuitNative, &countNative))
        return countNative
    }

    /// Gives the instructions a circuit comes to: its loops are run, its definitions are opened down to
    /// the gates of `stdgates.inc`, and its angles are worked out.
    ///
    /// On success `*instructions` is a handle to free with `qrace_instructions_free`; on failure it is
    /// null. A circuit with parameters that have no value is `QRACE_INVALID_INPUT`, and one that decides
    /// anything but an `if` or a `switch` by what it measures is `QRACE_UNSUPPORTED`.
    static func quantumCircuitGetInstructions(circuit: QuantumCircuit?) throws -> Instructions {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var instructionsNative: OpaquePointer?
        try check(qrace_quantum_circuit_get_instructions(circuitNative, &instructionsNative))
        return Instructions(instructionsNative)
    }

    /// Writes to `*name` the name of the parameter at `index`, from 0. The parameters are in the
    /// order the program declares them.
    ///
    /// The name is zero-terminated text the circuit owns: do not free it. It is valid until the
    /// circuit is freed.
    static func quantumCircuitGetParameter(circuit: QuantumCircuit?, index: Int) throws -> String? {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let indexNative = index
        var nameNative: UnsafePointer<CChar>?
        try check(qrace_quantum_circuit_get_parameter(circuitNative, indexNative, &nameNative))
        return readText(nameNative)
    }

    /// Writes to `*count` how many parameters the circuit has: the inputs of its program that are
    /// yet to be given a value, as `input float theta;`.
    static func quantumCircuitGetParameterCount(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var countNative = Int()
        try check(qrace_quantum_circuit_get_parameter_count(circuitNative, &countNative))
        return countNative
    }

    /// Writes to `*qreg` the quantum register at `index`, from 0. The registers are in the order
    /// of their qubits: those of a program that names hardware qubits come first, `$0` and up.
    static func quantumCircuitGetQreg(circuit: QuantumCircuit?, index: Int) throws -> Register {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let indexNative = index
        var qregNative = CQrace.QraceRegister()
        try check(qrace_quantum_circuit_get_qreg(circuitNative, indexNative, &qregNative))
        return Register.read(qregNative)
    }

    /// Writes to `*count` how many quantum registers the circuit has.
    static func quantumCircuitGetQregCount(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var countNative = Int()
        try check(qrace_quantum_circuit_get_qreg_count(circuitNative, &countNative))
        return countNative
    }

    /// Makes the circuit that undoes another: the inverse of each gate, the last first. A circuit that
    /// measures, resets, sets a bit or has an `if` or a `switch` on a bit is `QRACE_INVALID_INPUT`.
    ///
    /// On success `*inverse` is a handle to free with `qrace_quantum_circuit_free`; on failure it
    /// is null.
    static func quantumCircuitInverse(circuit: QuantumCircuit?) throws -> QuantumCircuit {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var inverseNative: OpaquePointer?
        try check(qrace_quantum_circuit_inverse(circuitNative, &inverseNative))
        return QuantumCircuit(inverseNative)
    }

    /// Measures a qubit into a bit.
    static func quantumCircuitMeasure(circuit: QuantumCircuit?, qubit: Int, clbit: Int) throws {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let qubitNative = qubit
        let clbitNative = clbit
        try check(qrace_quantum_circuit_measure(circuitNative, qubitNative, clbitNative))
    }

    /// Measures every qubit into a new register of bits, `meas`, after a barrier.
    static func quantumCircuitMeasureAll(circuit: QuantumCircuit?) throws {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        try check(qrace_quantum_circuit_measure_all(circuitNative))
    }

    /// Makes a circuit of `num_qubits` qubits in a register `q` and `num_clbits` bits in a register
    /// `c`, with the gates of `stdgates.inc`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null. More than 65536 qubits, or as many bits, is `QRACE_INVALID_INPUT`.
    static func quantumCircuitNew(numQubits: Int, numClbits: Int) throws -> QuantumCircuit {
        let numQubitsNative = numQubits
        let numClbitsNative = numClbits
        var circuitNative: OpaquePointer?
        try check(qrace_quantum_circuit_new(numQubitsNative, numClbitsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*num_clbits` how many bits the circuit has.
    static func quantumCircuitNumClbits(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var numClbitsNative = Int()
        try check(qrace_quantum_circuit_num_clbits(circuitNative, &numClbitsNative))
        return numClbitsNative
    }

    /// Writes to `*num_qubits` how many qubits the circuit has.
    static func quantumCircuitNumQubits(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var numQubitsNative = Int()
        try check(qrace_quantum_circuit_num_qubits(circuitNative, &numQubitsNative))
        return numQubitsNative
    }

    /// Makes the circuit that does another `exponent` times, or its inverse if that is below 0. One of
    /// more than 1,000,000 instructions is `QRACE_UNSUPPORTED`.
    ///
    /// On success `*power` is a handle to free with `qrace_quantum_circuit_free`; on failure it
    /// is null.
    static func quantumCircuitPower(circuit: QuantumCircuit?, exponent: Int32) throws -> QuantumCircuit {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let exponentNative = exponent
        var powerNative: OpaquePointer?
        try check(qrace_quantum_circuit_power(circuitNative, exponentNative, &powerNative))
        return QuantumCircuit(powerNative)
    }

    /// Puts a qubit back to 0.
    static func quantumCircuitReset(circuit: QuantumCircuit?, qubit: Int) throws {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        let qubitNative = qubit
        try check(qrace_quantum_circuit_reset(circuitNative, qubitNative))
    }

    /// Writes to `*size` how many operations the circuit has: its gates, measurements, resets and
    /// delays. The circuit is evaluated for it.
    static func quantumCircuitSize(circuit: QuantumCircuit?) throws -> Int {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var sizeNative = Int()
        try check(qrace_quantum_circuit_size(circuitNative, &sizeNative))
        return sizeNative
    }

    /// Writes the circuit as the text of an OpenQASM 3 program.
    ///
    /// On success `*qasm` is text to free with `qrace_free_string`; on failure it is null.
    static func quantumCircuitToQasm(circuit: QuantumCircuit?) throws -> String? {
        defer { withExtendedLifetime(circuit) {} }
        let circuitNative = circuit?.pointer
        var qasmNative: UnsafeMutablePointer<CChar>?
        try check(qrace_quantum_circuit_to_qasm(circuitNative, &qasmNative))
        return takeText(qasmNative)
    }

    /// Makes an ansatz of `ry` on each qubit, `reps` times followed by a layer of `cx` and `ry`
    /// again. It has real amplitudes only.
    ///
    /// Its parameters are `theta_0`, `theta_1` and on, in the order of the gates: `reps + 1` for
    /// each qubit. An ansatz of more than 100,000 gates is `QRACE_UNSUPPORTED`.
    ///
    /// On success `*circuit` is a handle to free with `qrace_quantum_circuit_free`; on failure it is
    /// null.
    static func realAmplitudes(numQubits: Int, entanglement: Entanglement, reps: Int) throws -> QuantumCircuit {
        let numQubitsNative = numQubits
        let entanglementNative = entanglement.native
        let repsNative = reps
        var circuitNative: OpaquePointer?
        try check(qrace_real_amplitudes(numQubitsNative, entanglementNative, repsNative, &circuitNative))
        return QuantumCircuit(circuitNative)
    }

    /// Writes to `*count` how many requests there are.
    static func requestsGetCount(requests: Requests?) throws -> Int {
        defer { withExtendedLifetime(requests) {} }
        let requestsNative = requests?.pointer
        var countNative = Int()
        try check(qrace_requests_get_count(requestsNative, &countNative))
        return countNative
    }

    /// Writes to `*request` the request at `index`, from 0.
    static func requestsGetRequest(requests: Requests?, index: Int) throws -> Request {
        defer { withExtendedLifetime(requests) {} }
        let requestsNative = requests?.pointer
        let indexNative = index
        var requestNative = CQrace.QraceRequest()
        try check(qrace_requests_get_request(requestsNative, indexNative, &requestNative))
        return Request.read(requestNative)
    }

    /// Makes the options of a job: 1024 shots, of which the bits are sent.
    ///
    /// On success `*options` is a handle to free with `qrace_run_options_free`; on failure it is null.
    static func runOptionsNew() throws -> RunOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_run_options_new(&optionsNative))
        return RunOptions(optionsNative)
    }

    /// Sets how far the backend works out what it measures: `QRACE_MEAS_CLASSIFIED` unless this is
    /// called.
    static func runOptionsSetMeasLevel(options: RunOptions?, measLevel: MeasLevel) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let measLevelNative = measLevel.native
        try check(qrace_run_options_set_meas_level(optionsNative, measLevelNative))
    }

    /// Sets whether the backend sends the points of each shot, as it does at
    /// `QRACE_MEAS_KERNELED` unless this is called, or only their mean, which is all there is at
    /// `QRACE_MEAS_RAW`. Bits always come shot by shot.
    static func runOptionsSetMeasReturn(options: RunOptions?, measReturn: MeasReturnType) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let measReturnNative = measReturn.native
        try check(qrace_run_options_set_meas_return(optionsNative, measReturnNative))
    }

    /// Sets the project whose time the job takes, by its id. A token that is for a project says it already,
    /// and a runner has no projects.
    static func runOptionsSetProjectId(options: RunOptions?, projectId: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let projectIdNative = try arena.copyText(projectId)
        try check(qrace_run_options_set_project_id(optionsNative, projectIdNative))
    }

    /// Sets how many times each circuit is run.
    static func runOptionsSetShots(options: RunOptions?, shots: UInt64) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let shotsNative = shots
        try check(qrace_run_options_set_shots(optionsNative, shotsNative))
    }

    /// Runs a circuit shot by shot, with the noise of the options if they have any, and counts what
    /// its bits measured.
    ///
    /// `options` is null, or what is asked of the run. On success `*result` is a handle to free
    /// with `qrace_simulation_result_free`; on failure it is null. A circuit of more qubits than the
    /// options allow is `QRACE_UNSUPPORTED`, and noise whose chances are not from 0 to 1, or whose
    /// times are not possible, is `QRACE_INVALID_INPUT`.
    static func simulate(circuit: QuantumCircuit?, options: SimulationOptions?) throws -> SimulationResult {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let optionsNative = options?.pointer
        var resultNative: OpaquePointer?
        try check(qrace_simulate(circuitNative, optionsNative, &resultNative))
        return SimulationResult(resultNative)
    }

    /// Makes the options a simulation has unless told otherwise: 1024 shots, a seed of its own for
    /// each run, at most 28 qubits, and no noise.
    ///
    /// On success `*options` is a handle to free with `qrace_simulation_options_free`; on failure it
    /// is null.
    static func simulationOptionsNew() throws -> SimulationOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_simulation_options_new(&optionsNative))
        return SimulationOptions(optionsNative)
    }

    /// Sets the most qubits a circuit may use, unless its gates are Clifford gates alone. A state
    /// takes 16 bytes times 2 to the power of its qubits, so each qubit more doubles it: the 28 it
    /// is unless set are 4 GiB.
    static func simulationOptionsSetMaxQubits(options: SimulationOptions?, maxQubits: Int) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let maxQubitsNative = maxQubits
        try check(qrace_simulation_options_set_max_qubits(optionsNative, maxQubitsNative))
    }

    /// Sets how noisy the qubits are. The options take a copy, so the noise model may be changed or
    /// freed after. Gates are exact unless this is set.
    static func simulationOptionsSetNoise(options: SimulationOptions?, noise: NoiseModel?) throws {
        defer { withExtendedLifetime(options) {} }
        defer { withExtendedLifetime(noise) {} }
        let optionsNative = options?.pointer
        let noiseNative = noise?.pointer
        try check(qrace_simulation_options_set_noise(optionsNative, noiseNative))
    }

    /// Sets what the random numbers start from: the same seed gives the same counts. Options whose
    /// seed is not set give each run a seed of its own, which its result names.
    static func simulationOptionsSetSeed(options: SimulationOptions?, seed: UInt64) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let seedNative = seed
        try check(qrace_simulation_options_set_seed(optionsNative, seedNative))
    }

    /// Sets how many times the circuit is run. A simulation with no shots is refused.
    static func simulationOptionsSetShots(options: SimulationOptions?, shots: UInt64) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let shotsNative = shots
        try check(qrace_simulation_options_set_shots(optionsNative, shotsNative))
    }

    /// Gives how many shots measured each value of the bits, as counts of their own.
    ///
    /// On success `*counts` is a handle to free with `qrace_counts_free`, which may outlive the
    /// result; on failure it is null.
    static func simulationResultGetCounts(result: SimulationResult?) throws -> Counts {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var countsNative: OpaquePointer?
        try check(qrace_simulation_result_get_counts(resultNative, &countsNative))
        return Counts(countsNative)
    }

    /// Writes to `*seed` the seed the run used: given again, it gives the same counts again.
    static func simulationResultGetSeed(result: SimulationResult?) throws -> UInt64 {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var seedNative = UInt64()
        try check(qrace_simulation_result_get_seed(resultNative, &seedNative))
        return seedNative
    }

    /// Writes to `*shots` how many times the circuit was run.
    static func simulationResultGetShots(result: SimulationResult?) throws -> UInt64 {
        defer { withExtendedLifetime(result) {} }
        let resultNative = result?.pointer
        var shotsNative = UInt64()
        try check(qrace_simulation_result_get_shots(resultNative, &shotsNative))
        return shotsNative
    }

    /// Makes an observable that is the same as another, and apart from it: a gradient or an
    /// expectation value may be worked out with one on a thread while the other is used, or freed.
    ///
    /// On success `*copy` is a handle to free with `qrace_sparse_pauli_op_free`; on failure it is null.
    static func sparsePauliOpCopy(observable: SparsePauliOp?) throws -> SparsePauliOp {
        defer { withExtendedLifetime(observable) {} }
        let observableNative = observable?.pointer
        var copyNative: OpaquePointer?
        try check(qrace_sparse_pauli_op_copy(observableNative, &copyNative))
        return SparsePauliOp(copyNative)
    }

    /// Makes the sum of some Pauli strings: `labels[i]` is multiplied by `coefficients[i]`.
    ///
    /// The strings are as long as one another, of 1 to 10,000 letters. On success `*observable` is a
    /// handle to free with `qrace_sparse_pauli_op_free`; on failure it is null.
    static func sparsePauliOpFromList(labels: [String?], coefficients: [Double]) throws -> SparsePauliOp {
        let arena = Arena()
        defer { arena.free() }
        let labelsNative = arena.copyArray(try labels.map { try arena.copyText($0) })
        let labelCountNative = try getLength("label_count", [labels.count])
        let coefficientsNative = arena.copyArray(coefficients)
        let coefficientCountNative = try getLength("coefficient_count", [coefficients.count])
        var observableNative: OpaquePointer?
        try check(qrace_sparse_pauli_op_from_list(labelsNative, labelCountNative, coefficientsNative, coefficientCountNative, &observableNative))
        return SparsePauliOp(observableNative)
    }

    /// Writes to `*term` the Pauli string at `index`, from 0, and its number. They are in the order
    /// they were given in.
    static func sparsePauliOpGetTerm(observable: SparsePauliOp?, index: Int) throws -> PauliTerm {
        defer { withExtendedLifetime(observable) {} }
        let observableNative = observable?.pointer
        let indexNative = index
        var termNative = CQrace.QracePauliTerm()
        try check(qrace_sparse_pauli_op_get_term(observableNative, indexNative, &termNative))
        return PauliTerm.read(termNative)
    }

    /// Writes to `*count` how many Pauli strings the observable is the sum of.
    static func sparsePauliOpGetTermCount(observable: SparsePauliOp?) throws -> Int {
        defer { withExtendedLifetime(observable) {} }
        let observableNative = observable?.pointer
        var countNative = Int()
        try check(qrace_sparse_pauli_op_get_term_count(observableNative, &countNative))
        return countNative
    }

    /// Writes to `*num_qubits` how many qubits the observable is on: how many letters each of its
    /// strings has.
    static func sparsePauliOpNumQubits(observable: SparsePauliOp?) throws -> Int {
        defer { withExtendedLifetime(observable) {} }
        let observableNative = observable?.pointer
        var numQubitsNative = Int()
        try check(qrace_sparse_pauli_op_num_qubits(observableNative, &numQubitsNative))
        return numQubitsNative
    }

    /// Gives the state that the gates of a circuit leave of a state, which stays as it is.
    ///
    /// On success `*evolved` is a handle to free with `qrace_statevector_free`; on failure it is null. The
    /// circuit is on as many qubits as the state, and one that measures or resets a qubit is
    /// `QRACE_INVALID_INPUT`.
    static func statevectorEvolve(statevector: Statevector?, circuit: QuantumCircuit?) throws -> Statevector {
        defer { withExtendedLifetime(statevector) {} }
        defer { withExtendedLifetime(circuit) {} }
        let statevectorNative = statevector?.pointer
        let circuitNative = circuit?.pointer
        var evolvedNative: OpaquePointer?
        try check(qrace_statevector_evolve(statevectorNative, circuitNative, &evolvedNative))
        return Statevector(evolvedNative)
    }

    /// Writes to `*value` what a state is expected to measure of an observable: its mean over many
    /// shots. An observable that is not on as many qubits as the state is `QRACE_INVALID_INPUT`.
    static func statevectorExpectationValue(statevector: Statevector?, observable: SparsePauliOp?) throws -> Double {
        defer { withExtendedLifetime(statevector) {} }
        defer { withExtendedLifetime(observable) {} }
        let statevectorNative = statevector?.pointer
        let observableNative = observable?.pointer
        var valueNative = Double()
        try check(qrace_statevector_expectation_value(statevectorNative, observableNative, &valueNative))
        return valueNative
    }

    /// Makes a state with a letter a qubit, qubit 0 last: `0`, `1`, `+` for `h` of a 0, `-` for `h` of
    /// a 1, and `r` and `l` for those with an `s` after the `h`.
    ///
    /// On success `*statevector` is a handle to free with `qrace_statevector_free`; on failure it is
    /// null.
    static func statevectorFromLabel(label: String?) throws -> Statevector {
        let arena = Arena()
        defer { arena.free() }
        let labelNative = try arena.copyText(label)
        var statevectorNative: OpaquePointer?
        try check(qrace_statevector_from_label(labelNative, &statevectorNative))
        return Statevector(statevectorNative)
    }

    /// Writes to `*amplitude` one amplitude of the state: the one at `index` of the array
    /// `qrace_statevector_get_amplitudes` gives.
    ///
    /// An index past the last amplitude is `QRACE_INVALID_INPUT`.
    static func statevectorGetAmplitude(statevector: Statevector?, index: Int) throws -> Complex {
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        let indexNative = index
        var amplitudeNative = CQrace.QraceComplex()
        try check(qrace_statevector_get_amplitude(statevectorNative, indexNative, &amplitudeNative))
        return Complex.read(amplitudeNative)
    }

    /// Writes to `*amplitudes` the amplitudes of the state, and to `*amplitude_count` how many
    /// there are: 2 to the power of the qubits.
    ///
    /// The amplitude at an index is that of the value of the qubits whose number the index is,
    /// where bit `q` of the number is qubit `q`. The array is the state's, and valid until the
    /// state is freed. On a failure neither is written.
    static func statevectorGetAmplitudes(statevector: Statevector?) throws -> [Complex] {
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        var amplitudesNative: UnsafePointer<CQrace.QraceComplex>?
        var amplitudeCountNative = 0
        try check(qrace_statevector_get_amplitudes(statevectorNative, &amplitudesNative, &amplitudeCountNative))
        return readArray(amplitudesNative, amplitudeCountNative).map { Complex.read($0) }
    }

    /// Gives how many bytes the amplitudes of the state take, or 0 if it is null.
    ///
    /// It is for a language whose garbage collector has to be told what a handle holds.
    static func statevectorGetMemorySize(statevector: Statevector?) -> Int {
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        let returnedNative = qrace_statevector_get_memory_size(statevectorNative)
        return returnedNative
    }

    /// Writes to `*probabilities` how likely each value of the qubits is to be measured, and to
    /// `*probabilities_count` how many there are: 2 to the power of the qubits.
    ///
    /// The probability at an index is that of the value whose number the index is, as with
    /// `qrace_statevector_get_amplitudes`. The array is the state's, and valid until the state is
    /// freed. The first call works it out, and takes half as much memory again as the state does.
    /// On a failure neither is written.
    static func statevectorGetProbabilities(statevector: Statevector?) throws -> [Double] {
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        var probabilitiesNative: UnsafePointer<Double>?
        var probabilitiesCountNative = 0
        try check(qrace_statevector_get_probabilities(statevectorNative, &probabilitiesNative, &probabilitiesCountNative))
        return readArray(probabilitiesNative, probabilitiesCountNative)
    }

    /// Measures some qubits of a state, which stays as it is, or every one if `qubit_count` is 0.
    ///
    /// `seed` is null, or what the random numbers start from. On success `*measured` is a handle to free
    /// with `qrace_measured_state_free`, which says what the qubits were and gives the state after that; on
    /// failure it is null.
    static func statevectorMeasure(statevector: Statevector?, qubits: [Int], seed: UInt64?) throws -> MeasuredState {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let seedNative = arena.copyOptional(seed)
        var measuredNative: OpaquePointer?
        try check(qrace_statevector_measure(statevectorNative, qubitsNative, qubitCountNative, seedNative, &measuredNative))
        return MeasuredState(measuredNative)
    }

    /// Writes to `*num_qubits` how many qubits the state is of.
    static func statevectorNumQubits(statevector: Statevector?) throws -> Int {
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        var numQubitsNative = Int()
        try check(qrace_statevector_num_qubits(statevectorNative, &numQubitsNative))
        return numQubitsNative
    }

    /// Measures every qubit of `shots` copies of a state, and counts what they were.
    ///
    /// `seed` is null, or what the random numbers start from: the same one gives the same counts. On
    /// success `*counts` is a handle to free with `qrace_counts_free`; on failure it is null.
    static func statevectorSampleCounts(statevector: Statevector?, shots: UInt64, seed: UInt64?) throws -> Counts {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(statevector) {} }
        let statevectorNative = statevector?.pointer
        let shotsNative = shots
        let seedNative = arena.copyOptional(seed)
        var countsNative: OpaquePointer?
        try check(qrace_statevector_sample_counts(statevectorNative, shotsNative, seedNative, &countsNative))
        return Counts(countsNative)
    }

    /// Makes the options an SVG drawing has unless told otherwise: rows of at most 25 columns, in
    /// its own size, for a light page.
    ///
    /// On success `*options` is a handle to free with `qrace_svg_options_free`; on failure it is
    /// null.
    static func svgOptionsNew() throws -> SvgOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_svg_options_new(&optionsNative))
        return SvgOptions(optionsNative)
    }

    /// Sets the most columns of the circuit a row has: a longer drawing goes on in a row below,
    /// marked with `»` and `«`. A `fold` of -1 is for one row as long as the circuit.
    static func svgOptionsSetFold(options: SvgOptions?, fold: Int32) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let foldNative = fold
        try check(qrace_svg_options_set_fold(optionsNative, foldNative))
    }

    /// Sets how many times its own size the drawing is shown at: 2 for twice as large. A scale
    /// that is not above 0, or is above 1000, is refused.
    static func svgOptionsSetScale(options: SvgOptions?, scale: Double) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let scaleNative = scale
        try check(qrace_svg_options_set_scale(optionsNative, scaleNative))
    }

    /// Sets whether the drawing is for a light page or a dark one.
    static func svgOptionsSetTheme(options: SvgOptions?, theme: Theme) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let themeNative = theme.native
        try check(qrace_svg_options_set_theme(optionsNative, themeNative))
    }

    /// Sets the most units a row is wide, before the drawing is scaled: a longer one goes on in a row
    /// below, as it does after the columns of the fold. A row has one column at least. A width that is
    /// not above 0, or is no finite number, is refused.
    static func svgOptionsSetWidth(options: SvgOptions?, width: Double) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let widthNative = width
        try check(qrace_svg_options_set_width(optionsNative, widthNative))
    }

    /// Makes a device that is the same as another, and apart from it: a circuit may be fitted to one
    /// on a thread while the other is used, or freed.
    ///
    /// On success `*copy` is a handle to free with `qrace_target_free`; on failure it is null.
    static func targetCopy(target: Target?) throws -> Target {
        defer { withExtendedLifetime(target) {} }
        let targetNative = target?.pointer
        var copyNative: OpaquePointer?
        try check(qrace_target_copy(targetNative, &copyNative))
        return Target(copyNative)
    }

    /// Makes the device a device configuration of qrace-control describes, from the text of its JSON or
    /// YAML file. Qubits and couplings that are not calibrated are left out.
    ///
    /// On success `*target` is a handle to free with `qrace_target_free`; on failure it
    /// is null.
    static func targetFromDeviceConfig(text: String?) throws -> Target {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        var targetNative: OpaquePointer?
        try check(qrace_target_from_device_config(textNative, &targetNative))
        return Target(targetNative)
    }

    /// Writes to `*coupling` the coupling at an index.
    static func targetGetCoupling(target: Target?, index: Int) throws -> Coupling {
        defer { withExtendedLifetime(target) {} }
        let targetNative = target?.pointer
        let indexNative = index
        var couplingNative = CQrace.QraceCoupling()
        try check(qrace_target_get_coupling(targetNative, indexNative, &couplingNative))
        return Coupling.read(couplingNative)
    }

    /// Writes to `*count` how many couplings the device has.
    static func targetGetCouplingCount(target: Target?) throws -> Int {
        defer { withExtendedLifetime(target) {} }
        let targetNative = target?.pointer
        var countNative = Int()
        try check(qrace_target_get_coupling_count(targetNative, &countNative))
        return countNative
    }

    /// Writes to `*qubits` the numbers of the device's qubits, and to `*qubit_count` how many there
    /// are. The array is the target's, and valid until the target is freed. On a failure neither is
    /// written.
    static func targetGetQubits(target: Target?) throws -> [Int] {
        defer { withExtendedLifetime(target) {} }
        let targetNative = target?.pointer
        var qubitsNative: UnsafePointer<Int>?
        var qubitCountNative = 0
        try check(qrace_target_get_qubits(targetNative, &qubitsNative, &qubitCountNative))
        return readArray(qubitsNative, qubitCountNative)
    }

    /// Makes a device of `num_qubits` qubits, counted from 0, with these couplings and gates. A gate
    /// has its name in `stdgates.inc`, or is `U`. More than 2048 qubits are `QRACE_UNSUPPORTED`.
    ///
    /// On success `*target` is a handle to free with `qrace_target_free`; on failure it is null.
    static func targetNew(numQubits: Int, couplings: [Coupling], basisGates: [String?]) throws -> Target {
        let arena = Arena()
        defer { arena.free() }
        let numQubitsNative = numQubits
        let couplingsNative = arena.copyArray(try couplings.map { try $0.makeNative(arena) })
        let couplingCountNative = try getLength("coupling_count", [couplings.count])
        let basisGatesNative = arena.copyArray(try basisGates.map { try arena.copyText($0) })
        let basisGateCountNative = try getLength("basis_gate_count", [basisGates.count])
        var targetNative: OpaquePointer?
        try check(qrace_target_new(numQubitsNative, couplingsNative, couplingCountNative, basisGatesNative, basisGateCountNative, &targetNative))
        return Target(targetNative)
    }

    /// Fits a circuit to a device: gives one that does the same, but for a phase of the whole state,
    /// with the gates of the device only, on qubits it couples.
    ///
    /// `options` is null, or how it is fitted. On success `*fitted` is a handle to free with
    /// `qrace_fitted_circuit_free`; on failure it is null. A circuit the device has no room for is
    /// `QRACE_INVALID_INPUT`.
    static func transpile(
        circuit: QuantumCircuit?,
        target: Target?,
        options: TranspileOptions?
    ) throws -> FittedCircuit {
        defer { withExtendedLifetime(circuit) {} }
        defer { withExtendedLifetime(target) {} }
        defer { withExtendedLifetime(options) {} }
        let circuitNative = circuit?.pointer
        let targetNative = target?.pointer
        let optionsNative = options?.pointer
        var fittedNative: OpaquePointer?
        try check(qrace_transpile(circuitNative, targetNative, optionsNative, &fittedNative))
        return FittedCircuit(fittedNative)
    }

    /// Makes the options a circuit is fitted with unless told otherwise: optimization level 2, a
    /// layout that is chosen, and a reset of the qubits it uses at its start.
    ///
    /// On success `*options` is a handle to free with `qrace_transpile_options_free`; on failure it
    /// is null.
    static func transpileOptionsNew() throws -> TranspileOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_transpile_options_new(&optionsNative))
        return TranspileOptions(optionsNative)
    }

    /// Sets the qubit of the device that each qubit of the circuit starts on. The options take a copy.
    static func transpileOptionsSetInitialLayout(options: TranspileOptions?, qubits: [Int]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let qubitsNative = arena.copyArray(qubits)
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        try check(qrace_transpile_options_set_initial_layout(optionsNative, qubitsNative, qubitCountNative))
    }

    /// Sets how much is done to make the circuit short, from 0 to 3. `qrace_transpile` refuses another
    /// level.
    static func transpileOptionsSetOptimizationLevel(options: TranspileOptions?, level: UInt8) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let levelNative = level
        try check(qrace_transpile_options_set_optimization_level(optionsNative, levelNative))
    }

    /// Sets whether the circuit starts by resetting the qubits it uses. A device starts a shot with
    /// them as its last one left them.
    static func transpileOptionsSetShouldResetQubits(options: TranspileOptions?, shouldResetQubits: Bool) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let shouldResetQubitsNative = shouldResetQubits
        try check(qrace_transpile_options_set_should_reset_qubits(optionsNative, shouldResetQubitsNative))
    }

}
