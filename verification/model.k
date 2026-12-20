import std;
import messaging_jetstream from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let pendings = [0, 2, 4];
    let reqs = [0, 1, 3];
    for pi in 3 {
        for ri in 3 {
            for exp_flag in 2 {
                var c = messaging_jetstream::new_consumer(10, 0, 4);
                c.ack_pending = pendings[pi];
                let r = messaging_jetstream::fetch_batch(c, reqs[ri], exp_flag == 1);
                let free = 4 - pendings[pi];
                let exp = reqs[ri] >= 1 && exp_flag == 0 && free > 0;
                let want = if reqs[ri] < free { reqs[ri] } else { free };
                let post = if exp {
                    r.rc == 0 && r.fetched == want && c.ack_pending == pendings[pi] + want && c.delivered_seq == want
                } else {
                    r.rc != 0 && c.ack_pending == pendings[pi] && c.delivered_seq == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
