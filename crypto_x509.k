namespace crypto_x509;

import std;

// SHA-512 constants use the fractional roots of consecutive primes.
let K512: u64[80] = [
    0x428a2f98d728ae22, 0x7137449123ef65cd, 0xb5c0fbcfec4d3b2f, 0xe9b5dba58189dbbc,
    0x3956c25bf348b538, 0x59f111f1b605d019, 0x923f82a4af194f9b, 0xab1c5ed5da6d8118,
    0xd807aa98a3030242, 0x12835b0145706fbe, 0x243185be4ee4b28c, 0x550c7dc3d5ffb4e2,
    0x72be5d74f27b896f, 0x80deb1fe3b1696b1, 0x9bdc06a725c71235, 0xc19bf174cf692694,
    0xe49b69c19ef14ad2, 0xefbe4786384f25e3, 0xfc19dc68b8cd5b5, 0x240ca1cc77ac9c65,
    0x2de92c6f592b0275, 0x4a7484aa6ea6e483, 0x5cb0a9dcbd41fbd4, 0x76f988da831153b5,
    0x983e5152ee66dfab, 0xa831c66d2db43210, 0xb00327c898fb213f, 0xbf597fc7beef0ee4,
    0xc6e00bf33da88fc2, 0xd5a79147930aa725, 0x6ca6351e003826f, 0x142929670a0e6e70,
    0x27b70a8546d22ffc, 0x2e1b21385c26c926, 0x4d2c6dfc5ac42aed, 0x53380d139d95b3df,
    0x650a73548baf63de, 0x766a0abb3c77b2a8, 0x81c2c92e47edaee6, 0x92722c851482353b,
    0xa2bfe8a14cf10364, 0xa81a664bbc423001, 0xc24b8b70d0f89791, 0xc76c51a30654be30,
    0xd192e819d6ef5218, 0xd69906245565a910, 0xf40e35855771202a, 0x106aa07032bbd1b8,
    0x19a4c116b8d2d0c8, 0x1e376c085141ab53, 0x2748774cdf8eeb99, 0x34b0bcb5e19b48a8,
    0x391c0cb3c5c95a63, 0x4ed8aa4ae3418acb, 0x5b9cca4f7763e373, 0x682e6ff3d6b2b8a3,
    0x748f82ee5defb2fc, 0x78a5636f43172f60, 0x84c87814a1f0ab72, 0x8cc702081a6439ec,
    0x90befffa23631e28, 0xa4506cebde82bde9, 0xbef9a3f7b2c67915, 0xc67178f2e372532b,
    0xca273eceea26619c, 0xd186b8c721c0c207, 0xeada7dd6cde0eb1e, 0xf57d4f7fee6ed178,
    0x6f067aa72176fba, 0xa637dc5a2c898a6, 0x113f9804bef90dae, 0x1b710b35131c471b,
    0x28db77f523047d84, 0x32caab7b40c72493, 0x3c9ebe0a15c9bebc, 0x431d67c49c100d4c,
    0x4cc5d4becb3e42b6, 0x597f299cfc657e2a, 0x5fcb6fab3ad6faec, 0x6c44198c4a475817];
fn sha512(data: const u8[:]) -> u8[64] {
    var h: u64[8] = [0x6a09e667f3bcc908, 0xbb67ae8584caa73b, 0x3c6ef372fe94f82b, 0xa54ff53a5f1d36f1,
       0x510e527fade682d1, 0x9b05688c2b3e6c1f, 0x1f83d9abfb41bd6b, 0x5be0cd19137e2179];
    var msg = str(data); msg.push(128); while msg.len % 128 != 120 { msg.push(0); }
    for j in 8 { msg.push(((data.len * 8) >> (8 * (7 - j))) as! u8); }
    for chunk in msg.len / 128 {
        var w: u64[80] = [0; 80]; for i in 128 { w[i / 8] = (w[i / 8] << 8) | msg[chunk * 128 + i]; }
        for i in 16..80 { let x = w[i - 15]; let y = w[i - 2];
            w[i] = w[i - 16] + (rotr(x, 1) ^ rotr(x, 8) ^ (x >> 7)) + w[i - 7] + (rotr(y, 19) ^ rotr(y, 61) ^ (y >> 6)); }
        var v = h;
        for i in 80 {
            let e = v[4]; let a = v[0];
            let t = v[7] + (rotr(e, 14) ^ rotr(e, 18) ^ rotr(e, 41)) + ((e & v[5]) ^ ((~e) & v[6])) + K512[i] + w[i];
            let u = (rotr(a, 28) ^ rotr(a, 34) ^ rotr(a, 39)) + ((a & v[1]) ^ (a & v[2]) ^ (v[1] & v[2]));
            for j in 7 { v[7 - j] = v[6 - j]; } v[4] += t; v[0] = t + u; }
        for i in 8 { h[i] += v[i]; } }
    var out: u8[64] = [0; 64]; for i in 64 { out[i] = (h[i / 8] >> (8 * (7 - i % 8))) as! u8; } return out;
}

// Edwards25519 in extended coordinates, radix 2^15.
struct Field { a: i64[17] = [0; 17] }
struct Point { x: Field, y: Field, z: Field, t: Field }
let ZERO = Field { .. };
let ONE = Field { [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] };
let D = Field { [30883, 9906, 14120, 12122, 2743, 10299, 4944, 14341, 6144, 29649, 26077, 14851, 14540, 32718, 2779, 13943, 20995] };
let SQRT_M1 = Field { [8368, 5149, 27805, 10096, 18316, 9724, 427, 8588, 10031, 30639, 25847, 26628, 12980, 15329, 5104, 4672, 11139] };
let ORDER: u8[32] = [237, 211, 245, 92, 26, 99, 18, 88, 214, 156, 247, 162, 222, 249, 222, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16];
let BASE:  u8[32] = [88, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102, 102];
fn reduce_field(v: Field) -> Field {
    var b = v;
    for pass in 3 {
        for i in 16 { b.a[i + 1] += b.a[i] >> 15; b.a[i] &= 32767; }
        b.a[0] += 19 * (b.a[16] >> 15); b.a[16] &= 32767; }
    var high = b.a[0] >= 32749; for j in 1..17 { if b.a[j] != 32767 { high = false; } }
    if high { let n = b.a[0] - 32749; b = ZERO; b.a[0] = n; }
    return b;
}
fn plus(a: Field, b: Field) -> Field { var r = ZERO; for i in 17 { r.a[i] = a.a[i] + b.a[i]; } return reduce_field(r); }
fn sub(a: Field, b: Field) -> Field { var r = ZERO; for i in 17 { r.a[i] = a.a[i] + 65534 - b.a[i]; } r.a[0] -= 36; return reduce_field(r); }
fn mul(a: Field, b: Field) -> Field {
    var r = ZERO; for i in 17 { for j in 17 { let k = i + j;
        if k >= 17 { r.a[k - 17] += 19 * a.a[i] * b.a[j]; } else { r.a[k] += a.a[i] * b.a[j]; } } }
    return reduce_field(r);
}
fn equal(a: Field, b: Field) -> bool { for i in 17 { if a.a[i] != b.a[i] { return false; } } return true; }
fn power(x: Field, exponent: const u8[:]) -> Field {
    var r = ONE; for i in 255 { let k = 254 - i; r = mul(r, r);
        if ((exponent[k / 8] >> (k % 8)) & 1) != 0 { r = mul(r, x); } } return r;
}
fn identity() -> Point { return Point { ZERO, ONE, ONE, ZERO }; }
fn unpack(s: const u8[:]) -> Point, bool {
    if s.len != 32 { return identity(), false; }
    var y = ZERO; for j in 255 { y.a[j / 15] |= (((s[j / 8] as i64) >> (j % 8)) & 1) << (j % 15); }
    if !equal(y, reduce_field(y)) { return identity(), false; }
    let inv: u8[32] = [235, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 127]; let root: u8[32] = [254, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 15];
    let yy = mul(y, y); let xx = mul(sub(yy, ONE), power(plus(mul(D, yy), ONE), inv));
    var x = power(xx, root); if !equal(mul(x, x), xx) { x = mul(x, SQRT_M1); }
    let sign = s[31] >> 7;
    if !equal(mul(x, x), xx) || (sign == 1 && equal(x, ZERO)) { return identity(), false; }
    if (x.a[0] & 1) != sign { x = sub(ZERO, x); }
    return Point { x, y, ONE, mul(x, y) }, true;
}
fn add_point(p: Point, q: Point) -> Point {
    let a = mul(sub(p.y, p.x), sub(q.y, q.x)); let b = mul(plus(p.y, p.x), plus(q.y, q.x));
    let c = mul(plus(D, D), mul(p.t, q.t)); let z = mul(p.z, q.z); let d = plus(z, z);
    let e = sub(b, a); let f = sub(d, c); let g = plus(d, c); let h = plus(b, a);
    return Point { mul(e, f), mul(g, h), mul(f, g), mul(e, h) };
}
fn scale(p: Point, s: const u8[:]) -> Point {
    var r = identity();
    for j in s.len * 8 { let i = s.len * 8 - 1 - j; r = add_point(r, r);
        if ((s[i / 8] >> (i % 8)) & 1) != 0 { r = add_point(r, p); } } return r;
}
fn same(p: Point, q: Point) -> bool {
    return equal(mul(p.x, q.z), mul(p.z, q.x)) && equal(mul(p.y, q.z), mul(p.z, q.y));
}
fn canonical(s: const u8[:]) -> bool {
    for j in 32 { let k = 31 - j; if s[k] != ORDER[k] { return s[k] < ORDER[k]; } } return false;
}
fn verify_signature(key: const u8[:], msg: const u8[:], sig: const u8[:]) -> bool {
    if sig.len != 64 || key.len != 32 || !canonical(sig[32..]) { return false; }
    let a, valid = unpack(key); if !valid || same(a, identity()) || !same(scale(a, ORDER), identity()) { return false; }
    let r, ok = unpack(sig[..32]); if !ok { return false; }
    let base, good = unpack(BASE); if !good { return false; }
    var input = str(sig[..32]); input.append(key); input.append(msg);
    let h = sha512(input);
    return same(scale(base, sig[32..]), add_point(r, scale(a, h)));
}

// Restricted DER decoder. Each child must fit entirely inside its parent.
struct Span { pos: i64 = 0, first: i64 = 0, end: i64 = 0 }
fn tlv(s: const u8[:], parent: Span&, tag: u8, out: Span&) -> bool {
    let i = parent.pos; if i < 0 || parent.end > s.len || i + 2 > parent.end || s[i] != tag { return false; }
    var n = s[i + 1] as i64; var start = i + 2;
    if n >= 128 {
        let count = n - 128; if count == 0 || count > 3 || start + count > parent.end || s[start] == 0 { return false; }
        n = 0; for j in count { n = n * 256 + s[start + j]; } if n < 128 { return false; } start += count; }
    if start + n > parent.end { return false; }
    out = Span { start, start, start + n }; parent.pos = start + n; return true;
}
fn algorithm(s: const u8[:], parent: Span&) -> bool {
    var a = Span { .. }; let oid: u8[5] = [6, 3, 43, 101, 112];
    return tlv(s, parent, 48, a) && s[a.first..a.end] == oid[..];
}
fn utc(s: const u8[:], v: Span&) -> i64 {
    var t = Span { .. }; if !tlv(s, v, 23, t) || t.end - t.first != 13 || s[t.end - 1] != 'Z' { return -1; }
    let digits = s[t.first..t.end - 1]; var x = 0;
    for c in digits { if c < '0' || c > '9' { return -1; } x = x * 10 + (c as i64) - 48; }
    return x + (if x < 500000000000 { 20000000000000 } else { 19000000000000 });
}
fn san(s: const u8[:], t: Span&, host: const u8[:]) -> bool {
    var ext = Span { .. }; var list = Span { .. }; var item = Span { .. }; var oid = Span { .. }; var value = Span { .. }; var names = Span { .. }; var dns = Span { .. };
    let san_id: u8[3] = [85, 29, 17];
    if !tlv(s, t, 163, ext) || !tlv(s, ext, 48, list) || !tlv(s, list, 48, item) || !tlv(s, item, 6, oid) || s[oid.first..oid.end] != san_id[..] { return false; }
    if !tlv(s, item, 4, value) || !tlv(s, value, 48, names) || !tlv(s, names, 130, dns) { return false; }
    if t.pos != t.end || ext.pos != ext.end || list.pos != list.end || item.pos != item.end || value.pos != value.end || names.pos != names.end { return false; }
    return s[dns.first..dns.end] == host;
}
fn validate_chain(s: const u8[:], root_key: const u8[:], host: const u8[:], now: i64, out: u8[:]) -> bool {
    if out.len != 32 || host.len == 0 || host.len > 253 { return false; }
    for c in host { if !((c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c == 45 || c == 46) { return false; } }
    var doc = Span { 0, 0, s.len }; var outer = Span { .. }; var t = Span { .. }; var sig = Span { .. };
    if !tlv(s, doc, 48, outer) || doc.pos != doc.end { return false; }
    let start = outer.pos;
    if !tlv(s, outer, 48, t) || !algorithm(s, outer) || !tlv(s, outer, 3, sig) || outer.pos != outer.end || sig.end - sig.first != 65 || s[sig.first] != 0 { return false; }
    var version = Span { .. }; var serial = Span { .. }; var issuer = Span { .. }; var validity = Span { .. }; var subject = Span { .. }; var spki = Span { .. }; var key = Span { .. };
    let v3: u8[3] = [2, 1, 2];
    if !tlv(s, t, 160, version) || s[version.first..version.end] != v3[..] || !tlv(s, t, 2, serial) || serial.end == serial.first || !algorithm(s, t) { return false; }
    if !tlv(s, t, 48, issuer) || !tlv(s, t, 48, validity) || !tlv(s, t, 48, subject) || !tlv(s, t, 48, spki) { return false; }
    let before = utc(s, validity); let after = utc(s, validity);
    if before < 0 || validity.pos != validity.end || now < before || now > after { return false; }
    if !algorithm(s, spki) || !tlv(s, spki, 3, key) || key.end - key.first != 33 || s[key.first] != 0 || spki.pos != spki.end { return false; }
    if !san(s, t, host) || !verify_signature(root_key, s[start..t.end], s[sig.first + 1..sig.end]) { return false; }
    for i in 32 { out[i] = s[key.first + 1 + i]; } return true;
}
