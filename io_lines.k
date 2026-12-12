namespace io_lines;
import std;
struct Reader { pending: u8[4096] = [0; 4096], used: i64 = 0, done: bool = false, }
fn lines_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid state"; } if rc == -2 { return "line too long"; } if rc == 0 { return "need input"; } if rc == 2 { return "end"; } return "line";
}
// Returns one line at most. Pass eof=true on every call with the final slice.
fn next_line(r: Reader&, src: const u8[:], pos: i64&, eof: bool, limit: i64, out: u8[>..]&) -> i64 {
    if pos < 0 || pos > src.len || limit < 0 || limit > 4096 || r.used < 0 || r.used > 4096 { return -1; }
    if r.done { return if pos == src.len { 2 } else { -1 }; }
    var end = pos;
    while end < src.len && src[end] != 10 {
        if end - pos >= limit - r.used { return -2; } end += 1;
    }
    let count = end - pos; if r.used + count > limit { return -2; }
    for i in count { r.pending[r.used + i] = src[pos + i]; }
    r.used += count; pos = end;
    let newline = end < src.len;
    if newline { pos += 1; } else if !eof { return 0; }
    if eof && pos == src.len { r.done = true; }
    if !newline && r.used == 0 { return 2; }
    var len = r.used; if newline && len > 0 && r.pending[len - 1] == 13 { len -= 1; }
    out.append(r.pending[0..len]); r.used = 0; return 1;
}
