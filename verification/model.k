import std;
import web_response from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let codes = [199, 200, 204, 205, 206, 304, 404, 600]; let names = ["ETag", "connection", "Content-Length", "Transfer-Encoding", "Bad Field"];
    var n = 0; for a in 8 { for j in 5 { for size in 3 { for mode in 3 {
        let body = "xy"[0..size]; let hdr = [web_response::Field { names[j], "v" }]; var out = str("!");
        let rc = web_response::build(codes[a], mode == 1, hdr, body, if mode == 2 { 1 } else { 0 }, 1024, out);
        let no_body = a == 2 || a == 3 || a == 5;
        let ok = a > 0 && a < 7 && j == 0 && (!no_body || (size == 0 && mode != 2));
        var post = out[..] == "!";
        if ok {
            let header, payload, found = split_once(out[1..], "\r\n\r\n");
            let parts = ["0\r\n\r\n", "1\r\nx\r\n0\r\n\r\n", "1\r\nx\r\n1\r\ny\r\n0\r\n\r\n"];
            post = found && find(header, "ETag: v") >= 0 && (if mode == 2 { payload == parts[size] } else { if mode == 1 { payload.len == 0 } else { payload == body } });
        }
        law(n, ok, rc == 0, post); n += 1;
    } } } }
}
