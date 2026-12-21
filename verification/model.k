import std;
import io_lines from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for prefix in 4 { for extra in 4 { for limit in 7 { for mode in 3 {
        var r = io_lines::Reader { .. }; var p = 0; var out = str("!");
        let a = "abc"[0..prefix]; let b = "xyz"[0..extra];
        assert(io_lines::next_line(r, a, p, false, 6, out) == 0); p = 0;
        let src = str(b, if mode == 0 { "\nZ" } else { "" });
        let rc = io_lines::next_line(r, src, p, mode == 1, limit, out);
        let n = prefix + extra; let want = n <= limit;
        let emitted = want && (mode == 0 || (mode == 1 && n > 0)); var expected = str("!");
        if emitted { expected.append(a); expected.append(b); }
        let retained = if !want { prefix } else { if emitted { 0 } else { n } };
        law(k, want, rc >= 0, io_lines::pending_len(r) == retained && out[..] == expected[..] && p == (if want { extra + (if mode == 0 { 1 } else { 0 }) } else { 0 }) && (rc == 1) == emitted && (want || r.pending[0..prefix] == a)); k += 1;
    } } } }
    for n in 0..5 {
        var r = io_lines::Reader { .. }; var p = 0; var out = str("");
        let s = "abcd"[0..n];
        assert(io_lines::next_line(r, s, p, false, 8, out) == 0);
        let flushed = io_lines::flush_pending(r, out);
        let want = n > 0;
        let done_before = io_lines::is_done(r);
        io_lines::reset(r);
        law(k, want, flushed, done_before && !io_lines::is_done(r) && io_lines::pending_len(r) == 0 && out[..] == s && io_lines::count_lines(s) == (if n > 0 { 1 } else { 0 }));
        k += 1;
    }
}
