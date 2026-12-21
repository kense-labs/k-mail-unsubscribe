namespace mail_unsubscribe;
import std;
import .internal.mail_unsubscribe_core;

struct SuppressionList {
    hashes: u64[16] = [0; 16],
    count:  i64     = 0,
}

struct UnsubResult {
    ok:                   bool = false,
    rc:                   i64  = 0,
    already_unsubscribed: bool = false,
    total_suppressed:     i64  = 0,
}

inline fn new_list() -> SuppressionList {
    return SuppressionList { .. };
}

inline fn unsubscribe_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_one_click_body"; }
    if rc == 2 { return "unsubscribe_uri_must_be_https"; }
    if rc == 3 { return "invalid_unsubscribe_token"; }
    if rc == 4 { return "suppression_list_full"; }
    return "unknown_unsubscribe_error";
}

inline fn make_token(secret: const u8[:], recipient: const u8[:]) -> u64 {
    return mail_unsubscribe_core::sign_rcpt(secret, recipient);
}

inline fn unsubscribe(
    st:        SuppressionList&,
    uri:       const u8[:],
    body:      const u8[:],
    recipient: const u8[:],
    secret:    const u8[:],
    token:     u64,
) -> UnsubResult {
    if body != "List-Unsubscribe=One-Click" {
        return UnsubResult { ok: false, rc: 1, total_suppressed: st.count, .. };
    }
    if !mail_unsubscribe_core::is_https(uri) {
        return UnsubResult { ok: false, rc: 2, total_suppressed: st.count, .. };
    }
    if recipient.len == 0 || token != mail_unsubscribe_core::sign_rcpt(secret, recipient) {
        return UnsubResult { ok: false, rc: 3, total_suppressed: st.count, .. };
    }
    let rh = mail_unsubscribe_core::sign_rcpt("rcpt", recipient);
    for i in st.count {
        if st.hashes[(i) & 15] == rh {
            return UnsubResult { ok: true, rc: 0, already_unsubscribed: true, total_suppressed: st.count };
        }
    }
    if st.count >= 16 {
        return UnsubResult { ok: false, rc: 4, total_suppressed: st.count, .. };
    }
    st.hashes[(st.count) & 15] = rh;
    st.count += 1;
    return UnsubResult { ok: true, rc: 0, already_unsubscribed: false, total_suppressed: st.count };
}
