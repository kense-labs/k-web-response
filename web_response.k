namespace web_response;
import std;
import net;
struct Field { name: u8[..64], value: u8[..1024] }
fn response_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid status or framing"; } if rc == 2 { return "invalid header"; } if rc == 3 { return "response budget exceeded"; } return "transport failed";
}
fn reason(code: i64) -> const u8[:] {
    if code == 200 { return "OK"; } if code == 204 { return "No Content"; } if code == 206 { return "Partial Content"; } if code == 304 { return "Not Modified"; }
    if code == 400 { return "Bad Request"; } if code == 403 { return "Forbidden"; } if code == 404 { return "Not Found"; } if code == 405 { return "Method Not Allowed"; }
    if code == 412 { return "Precondition Failed"; } if code == 413 { return "Content Too Large"; } if code == 416 { return "Range Not Satisfiable"; } if code == 500 { return "Internal Server Error"; }
    return "";
}
fn lower(s: const u8[:]) -> u8[>..] {
    var buf = str(""); for c in s { buf.push(if c >= 65 && c <= 90 { c + 32 } else { c }); } return buf;
}
fn build(code: i64, head: bool, headers: const Field[:], body: const u8[:], chunk: i64, limit: i64, out: u8[>..]&) -> i64 {
    let empty = code == 204 || code == 304;
    if code < 200 || code > 599 || chunk < 0 || chunk > 1048576 || (empty && body.len != 0) || ((head || empty) && chunk != 0) || (code == 205 && (body.len != 0 || chunk != 0)) { return 1; }
    if headers.len > 32 { return 2; }
    var buf = str("HTTP/1.1 ", code, " ", reason(code), "\r\n");
    for i in headers.len {
        let h = headers[i]; if h.name.len == 0 { return 2; }
        for c in h.name { if !ascii::is_alnum(c) && c != 45 && c != 95 { return 2; } }
        for c in h.value { if (c < 32 && c != 9) || c == 127 { return 2; } }
        let name = lower(h.name);
        if name[..] == "content-length" || name[..] == "transfer-encoding" || name[..] == "connection" || name[..] == "trailer" { return 2; }
        for j in i { let prev = lower(headers[j].name); if prev[..] == name[..] { return 2; } }
        buf.append(h.name); buf.append(": "); buf.append(h.value); buf.append("\r\n");
    }
    if chunk > 0 { buf.append("Transfer-Encoding: chunked\r\n"); }
    else if !empty { buf.append(str("Content-Length: ", body.len, "\r\n")); }
    buf.append("Connection: close\r\n\r\n");
    if limit < 0 || buf.len > limit { return 3; }
    if !head && chunk == 0 {
        if body.len > limit - buf.len { return 3; } buf.append(body);
    } else if chunk > 0 {
        var i = 0;
        while i < body.len {
            let n = if chunk < body.len - i { chunk } else { body.len - i };
            format_uint(buf, n as u64, 16, 0, 48); buf.append("\r\n");
            if n + 2 > limit - buf.len { return 3; }
            buf.append(body[i..i + n]); buf.append("\r\n"); i += n;
        }
        buf.append("0\r\n\r\n"); if buf.len > limit { return 3; }
    }
    out.append(buf); return 0;
}
// The caller transfers ownership of the connected socket.
fn send_response(fd: i64, ms: i32, code: i64, head: bool, headers: const Field[:], body: const u8[:], chunk: i64, limit: i64) -> i64 {
    if fd <= 0 { return 4; } defer net::close(fd);
    var wire = str(""); let rc = build(code, head, headers, body, chunk, limit, wire); if rc != 0 { return rc; }
    if ms <= 0 || !net::set_timeout(fd, ms, ms) || !net::write_all(fd, wire) { return 4; } return 0;
}
