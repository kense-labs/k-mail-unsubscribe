namespace mail_unsubscribe_core;
import std;

inline fn is_https(u: const u8[:]) -> bool {
    return u.len >= 9 && u[..8] == "https://";
}

inline fn sign_rcpt(secret: const u8[:], rcpt: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in secret.len { h = (h ^ (secret[i] as u64)) * 1099511628211; }
    h = (h ^ 58) * 1099511628211;
    for i in rcpt.len { h = (h ^ (rcpt[i] as u64)) * 1099511628211; }
    return h;
}
