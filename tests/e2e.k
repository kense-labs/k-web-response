import std;
import web_response from "..";
import net;
fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    for mode in 3 {
        let fd = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); assert(fd > 0); defer net::close(fd);
        let peer = net::accept(l, 1000); assert(peer > 0 && net::set_timeout(fd, 1000, 1000));
        let fields = [web_response::Field { "Content-Type", "text/plain" }];
        let rc = web_response::send_response(peer, 1000, 200, mode == 1, fields, "abcde", if mode == 0 { 2 } else { 0 }, if mode == 2 { 1 } else { 1024 });
        var wire = str(""); loop { let n = net::read(fd, wire, 7); assert(n >= 0); if n == 0 { break; } }
        if mode == 0 { assert(rc == 0 && ends_with(wire, "\r\n\r\n2\r\nab\r\n2\r\ncd\r\n1\r\ne\r\n0\r\n\r\n")); }
        if mode == 1 { assert(rc == 0 && ends_with(wire, "Content-Length: 5\r\nConnection: close\r\n\r\n")); }
        if mode == 2 { assert(rc == 3 && wire.len == 0); }
    }
    var marker = str("x"); let fields = [web_response::Field { "Name", "a\r\nb" }]; assert(web_response::build(200, false, fields, "", 0, 80, marker) == 2 && marker[..] == "x");
    print("E2E OK");
}
