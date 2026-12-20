import std;
import crypto_hkdf from "..";
fn main() {
    // RFC 5869 Appendix A.1.
    let ikm: u8[22] = [11; 22]; let salt = "\x00\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c";
    let info = "\xf0\xf1\xf2\xf3\xf4\xf5\xf6\xf7\xf8\xf9"; let expected = "\x3c\xb2\x5f\x25\xfa\xac\xd5\x7a\x90\x43\x4f\x64\xd0\x36\x2f\x2a\x2d\x2d\x0a\x90\xcf\x1a\x5a\x4c\x5d\xb0\x2d\x56\xec\xc4\xc5\xbf\x34\x00\x72\x08\xd5\xb8\x87\x18\x58\x65";
    var key = crypto_hkdf::Key { .. }; var out = str("!");
    assert(crypto_hkdf::extract(key, "HKDF-SHA256", salt, ikm) == 0 && key.prk[..] == "\x07\x77\x09\x36\x2c\x2e\x32\xdf\x0d\xdc\x3f\x0d\xc4\x7b\xba\x63\x90\xb6\xc7\x3b\xb5\x0f\x9c\x31\x22\xec\x84\x4a\xd7\xc2\xb3\xe5");
    var bad = str(expected); bad[41] ^= 1;
    assert(crypto_hkdf::hkdf_diagnostic(crypto_hkdf::expand_checked(key, info, bad, out)) == "confirmation failed" && out.len == 1);
    assert(crypto_hkdf::extract(key, "unknown", salt, ikm) == 1 && crypto_hkdf::expand_checked(key, info, expected, out) == 0 && out[1..] == expected);
    var maxout = str(""); assert(crypto_hkdf::expand_key(key, info, 8160, maxout) == 0 && maxout[8128..] == "\x76\xa3\xf7\x8b\xcf\xfe\x95\xfe\xcf\x91\x92\x3c\x22\xad\x6e\xe6\x4d\x48\xa6\xd1\xb9\x81\xd7\xe5\x23\xd5\xc0\xf2\x21\x54\xee\x88");
    crypto_hkdf::release(key); assert(crypto_hkdf::expand_key(key, info, 42, out) == 2 && !key.active && out.len == 43);
    for b in key.prk { assert(b == 0); }
    var salt65: u8[65] = [1; 65]; var ikm60: u8[60] = [2; 60]; var info40: u8[40] = [3; 40];
    var k2 = crypto_hkdf::Key { .. }; var o2 = str("");
    assert(crypto_hkdf::extract(k2, "HKDF-SHA256", salt65[..], ikm60[..]) == 0 && crypto_hkdf::expand_key(k2, info40[..], 64, o2) == 0 && o2.len == 64);
    print("E2E OK");
}
