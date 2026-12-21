namespace io_lines;
import std;
struct Reader { pending: u8[4096] = [0; 4096], used: i64 = 0, done: bool = false, }
inline fn lines_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid state"; } if rc == -2 { return "line too long"; } if rc == 0 { return "need input"; } if rc == 2 { return "end"; } return "line";
}
// Returns one line at most. Pass eof=true on every call with the final slice.
inline fn next_line(r: Reader&, src: const u8[:], pos: i64&, eof: bool, limit: i64, out: u8[>..]&) -> i64 {
    let p0 = pos;
    if p0 < 0 || p0 > src.len || limit < 0 || limit > 4096 || r.used < 0 || r.used > 4096 { return -1; }
    if r.done { return if p0 == src.len { 2 } else { -1 }; }
    let view = src[p0..];
    let used0 = r.used;
    let room = limit - used0;
    var end_scan = 0;
    while end_scan < view.len && view[end_scan] != 10 {
        if end_scan >= room { return -2; } end_scan += 1;
    }
    let count = end_scan;
    if r.used + count > limit { return -2; }
    let end = used0 + count;
    if used0 >= 0 && used0 <= end && end <= 4096 && count >= 0 && count <= view.len {
        let d = r.pending[used0..end];
        let s = view[0..count];
        let m = if d.len < s.len { d.len } else { s.len };
        for i in m { d[i] = s[i]; }
    }
    r.used = end; pos = p0 + count;
    let newline = count < view.len;
    if newline { pos += 1; } else if !eof { return 0; }
    if eof && pos == src.len { r.done = true; }
    if !newline && r.used == 0 { return 2; }
    let u = r.used;
    if u < 0 || u > 4096 { return -1; }
    let len = if newline && u > 0 && r.pending[u - 1] == 13 { u - 1 } else { u };
    if len >= 0 && len <= 4096 { out.append(r.pending[0..len]); }
    r.used = 0; return 1;
}
inline fn reset(r: Reader&) { r.used = 0; r.done = false; }
inline fn pending_len(r: const Reader&) -> i64 { return r.used; }
inline fn is_done(r: const Reader&) -> bool { return r.done; }
inline fn flush_pending(r: Reader&, out: u8[>..]&) -> bool {
    r.done = true;
    let u = r.used;
    if u <= 0 || u > 4096 { r.used = 0; return false; }
    out.append(r.pending[0..u]);
    r.used = 0;
    return true;
}
inline fn count_lines(src: const u8[:]) -> i64 {
    if src.len == 0 { return 0; }
    var n: i64 = 0;
    for i in src.len {
        if src[i] == 10 { n += 1; }
    }
    if src[src.len - 1] != 10 { n += 1; }
    return n;
}
