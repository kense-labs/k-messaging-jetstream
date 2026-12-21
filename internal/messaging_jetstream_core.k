namespace messaging_jetstream_core;
import std;

inline fn min3(a: i64, b: i64, c: i64) -> i64 {
    var m = if a < b { a } else { b };
    if c < m { m = c; }
    return m;
}
