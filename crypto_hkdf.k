namespace crypto_hkdf;
import std;
import .internal.digest_hmac;
struct Key { prk: u8[32] = [0; 32], active: bool = false }
inline fn hkdf_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } if rc == 2 { return "inactive key"; } if rc == 3 { return "invalid length"; } return "confirmation failed"; }
inline fn release(key: Key&) { key = Key { .. }; }
fn extract(key: Key&, algorithm: const u8[:], salt: const u8[:], ikm: const u8[:]) -> i64 {
    if algorithm != "HKDF-SHA256" { return 1; }
    var tmp = Key { active: true, .. }; let rc = digest_hmac::authenticate("HMAC-SHA256", salt, ikm, tmp.prk); if rc != 0 { return 1; } key = tmp; return 0;
}
fn expand_key(key: const Key&, info: const u8[:], n: i64, out: u8[>..]&) -> i64 {
    if !key.active { return 2; } if n < 0 || n > 8160 { return 3; }
    var base = digest_hmac::State { .. }; digest_hmac::init(base, "HMAC-SHA256", key.prk[..]);
    var t: u8[32] = [0; 32]; var left = n;
    for i in 0..((n + 31) / 32) {
        var st = base;
        if i > 0 { digest_hmac::update(st, t[..]); }
        digest_hmac::update(st, info);
        let suffix: u8[1] = [(i + 1) as! u8];
        digest_hmac::update(st, suffix[..]);
        digest_hmac::finish(st, t);
        let take = if left < 32 { left } else { 32 };
        out.append(t[0..take]); left -= take;
    }
    for j in 32 { t[j] = 0; } return 0;
}
fn expand_checked(key: const Key&, info: const u8[:], expected: const u8[:], out: u8[>..]&) -> i64 {
    if expected.len == 0 { return 3; } var buf = str(""); let rc = expand_key(key, info, expected.len, buf); if rc != 0 { return rc; }
    var diff: u8 = 0; for i in expected.len { if i < buf.len { diff |= buf[i] ^ expected[i]; } }
    if diff == 0 { out.append(buf); } for i in buf.len { buf[i] = 0; }
    return if diff == 0 { 0 } else { 4 };
}
