import std;
import messaging_jetstream from "..";

fn main() {
    // 01: fetch capped by max_ack_pending
    var c = messaging_jetstream::new_consumer(20, 0, 5);
    let r1 = messaging_jetstream::fetch_batch(c, 3, false);
    assert(r1.ok && r1.fetched == 3 && r1.ack_pending == 3 && r1.delivered_seq == 3);
    let r2 = messaging_jetstream::fetch_batch(c, 4, false);
    assert(r2.ok && r2.fetched == 2 && r2.ack_pending == 5 && r2.delivered_seq == 5);

    // 02: diagnostics for max_ack_pending reached, expired, invalid batch
    let e1 = messaging_jetstream::fetch_batch(c, 1, false);
    assert(!e1.ok && e1.rc == 2 && messaging_jetstream::jetstream_diagnostic(e1.rc) == "max_ack_pending_reached");
    let e2 = messaging_jetstream::fetch_batch(c, 1, true);
    assert(!e2.ok && e2.rc == 3 && messaging_jetstream::jetstream_diagnostic(e2.rc) == "fetch_request_expired");
    let e3 = messaging_jetstream::fetch_batch(c, 0, false);
    assert(!e3.ok && e3.rc == 1 && messaging_jetstream::jetstream_diagnostic(e3.rc) == "invalid_batch_or_timeout");

    // 03: releasing ack_pending allows subsequent fetch
    c.ack_pending -= 2;
    let r3 = messaging_jetstream::fetch_batch(c, 5, false);
    assert(r3.ok && r3.fetched == 2 && c.delivered_seq == 7);
    // diagnostic coverage
    assert(messaging_jetstream::jetstream_diagnostic(0) == "ok");
    assert(messaging_jetstream::jetstream_diagnostic(1) == "invalid_batch_or_timeout");
    assert(messaging_jetstream::jetstream_diagnostic(2) == "max_ack_pending_reached");
    assert(messaging_jetstream::jetstream_diagnostic(3) == "fetch_request_expired");
    assert(messaging_jetstream::jetstream_diagnostic(99) == "unknown_jetstream_error");
    assert(messaging_jetstream::jetstream_diagnostic(-1) == "unknown_jetstream_error");
    print("E2E OK");
}
