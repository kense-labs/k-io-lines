import std;
import io_lines from "..";
fn main() {
    let s = "a\r\n\n中\nx\r";
    let lines = ["a", "", "中", "x\r"];
    for mask in 512 {
        var r = io_lines::Reader { .. }; var start = 0; var count = 0;
        for i in s.len {
            if (mask & (1 << i)) == 0 && i + 1 != s.len { continue; }
            let chunk = s[start..i + 1]; var pos = 0;
            loop {
                var out = str(""); let rc = io_lines::next_line(r, chunk, pos, i + 1 == s.len, 4, out);
                if rc == 0 || rc == 2 { break; }
                assert(rc == 1 && count < 4 && out[..] == lines[count]); count += 1;
            }
            assert(pos == chunk.len); start = i + 1;
        }
        assert(count == 4 && r.done && r.used == 0);
    }
    var r = io_lines::Reader { .. }; var p = 0; var line = str("");
    assert(io_lines::next_line(r, "", p, false, 3, line) == 0);
    assert(io_lines::next_line(r, "ab", p, false, 3, line) == 0 && p == 2); p = 0;
    assert(io_lines::lines_diagnostic(io_lines::next_line(r, "cd\n", p, true, 3, line)) == "line too long" && p == 0 && r.used == 2);
    assert(io_lines::next_line(r, "cd\n", p, true, 4, line) == 1 && line[..] == "abcd" && p == 3);
    assert(io_lines::is_done(r) && io_lines::pending_len(r) == 0);
    io_lines::reset(r);
    assert(!io_lines::is_done(r) && io_lines::pending_len(r) == 0);
    p = 0; var tail = str("");
    assert(io_lines::next_line(r, "part", p, false, 8, tail) == 0 && io_lines::pending_len(r) == 4);
    assert(io_lines::flush_pending(r, tail) && tail[..] == "part" && io_lines::is_done(r) && !io_lines::flush_pending(r, tail));
    assert(io_lines::count_lines("") == 0 && io_lines::count_lines("a\nb\n") == 2 && io_lines::count_lines("a\nb") == 2);
    print("E2E OK");
}
