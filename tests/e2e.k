import std;
import mail_unsubscribe from "..";

fn main() {
    // 01: valid RFC 8058 one-click unsubscribe + idempotent second call
    var list = mail_unsubscribe::new_list();
    let tok = mail_unsubscribe::make_token("sec123", "alice@k.io");
    let r1 = mail_unsubscribe::unsubscribe(list, "https://k.io/unsub", "List-Unsubscribe=One-Click", "alice@k.io", "sec123", tok);
    assert(r1.ok && !r1.already_unsubscribed && r1.total_suppressed == 1);
    let r2 = mail_unsubscribe::unsubscribe(list, "https://k.io/unsub", "List-Unsubscribe=One-Click", "alice@k.io", "sec123", tok);
    assert(r2.ok && r2.already_unsubscribed && r2.total_suppressed == 1);

    // 02: diagnostics for bad body, http URI, tampered token
    let e1 = mail_unsubscribe::unsubscribe(list, "https://k.io/unsub", "wrong", "bob@k.io", "sec123", tok);
    assert(!e1.ok && e1.rc == 1 && mail_unsubscribe::unsubscribe_diagnostic(e1.rc) == "invalid_one_click_body");
    let e2 = mail_unsubscribe::unsubscribe(list, "http://k.io/unsub", "List-Unsubscribe=One-Click", "bob@k.io", "sec123", tok);
    assert(!e2.ok && e2.rc == 2 && mail_unsubscribe::unsubscribe_diagnostic(e2.rc) == "unsubscribe_uri_must_be_https");
    let e3 = mail_unsubscribe::unsubscribe(list, "https://k.io/unsub", "List-Unsubscribe=One-Click", "bob@k.io", "sec123", tok ^ 1);
    assert(!e3.ok && e3.rc == 3 && mail_unsubscribe::unsubscribe_diagnostic(e3.rc) == "invalid_unsubscribe_token");

    // 03: second recipient added cleanly
    let tok2 = mail_unsubscribe::make_token("sec123", "bob@k.io");
    let r3 = mail_unsubscribe::unsubscribe(list, "https://k.io/unsub", "List-Unsubscribe=One-Click", "bob@k.io", "sec123", tok2);
    assert(r3.ok && r3.total_suppressed == 2);
    // diagnostic coverage
    assert(mail_unsubscribe::unsubscribe_diagnostic(0) == "ok");
    assert(mail_unsubscribe::unsubscribe_diagnostic(1) == "invalid_one_click_body");
    assert(mail_unsubscribe::unsubscribe_diagnostic(2) == "unsubscribe_uri_must_be_https");
    assert(mail_unsubscribe::unsubscribe_diagnostic(3) == "invalid_unsubscribe_token");
    assert(mail_unsubscribe::unsubscribe_diagnostic(4) == "suppression_list_full");
    assert(mail_unsubscribe::unsubscribe_diagnostic(99) == "unknown_unsubscribe_error");
    assert(mail_unsubscribe::unsubscribe_diagnostic(-1) == "unknown_unsubscribe_error");
    // edge coverage
    var full_list = mail_unsubscribe::new_list();
    full_list.count = 16;
    let tok_f = mail_unsubscribe::make_token("sec123", "full@k.io");
    let e4 = mail_unsubscribe::unsubscribe(full_list, "https://k.io/unsub", "List-Unsubscribe=One-Click", "full@k.io", "sec123", tok_f);
    assert(!e4.ok && e4.rc == 4 && mail_unsubscribe::unsubscribe_diagnostic(e4.rc) == "suppression_list_full");
    print("E2E OK");
}
