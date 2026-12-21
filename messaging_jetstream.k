namespace messaging_jetstream;
import std;
import .internal.messaging_jetstream_core;

struct PullConsumer {
    stream_last_seq: i64 = 0,
    delivered_seq:   i64 = 0,
    ack_pending:     i64 = 0,
    max_ack_pending: i64 = 16,
}

struct BatchFetch {
    ok:            bool = false,
    rc:            i64  = 0,
    fetched:       i64  = 0,
    ack_pending:   i64  = 0,
    delivered_seq: i64  = 0,
}

inline fn new_consumer(stream_last_seq: i64, delivered_seq: i64, max_ack_pending: i64) -> PullConsumer {
    var mp = if max_ack_pending < 1 { 1 } else { max_ack_pending };
    return PullConsumer { stream_last_seq: stream_last_seq, delivered_seq: delivered_seq, ack_pending: 0, max_ack_pending: mp };
}

inline fn jetstream_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_batch_or_timeout"; }
    if rc == 2 { return "max_ack_pending_reached"; }
    if rc == 3 { return "fetch_request_expired"; }
    return "unknown_jetstream_error";
}

inline fn fetch_batch(st: PullConsumer&, batch_req: i64, expired: bool) -> BatchFetch {
    if batch_req < 1 || st.delivered_seq > st.stream_last_seq {
        return BatchFetch { ok: false, rc: 1, ack_pending: st.ack_pending, delivered_seq: st.delivered_seq, .. };
    }
    if expired {
        return BatchFetch { ok: false, rc: 3, ack_pending: st.ack_pending, delivered_seq: st.delivered_seq, .. };
    }
    let free_slots = st.max_ack_pending - st.ack_pending;
    if free_slots <= 0 {
        return BatchFetch { ok: false, rc: 2, ack_pending: st.ack_pending, delivered_seq: st.delivered_seq, .. };
    }
    let avail = st.stream_last_seq - st.delivered_seq;
    let take = messaging_jetstream_core::min3(batch_req, free_slots, avail);
    st.delivered_seq += take;
    st.ack_pending += take;
    return BatchFetch { ok: true, rc: 0, fetched: take, ack_pending: st.ack_pending, delivered_seq: st.delivered_seq };
}
