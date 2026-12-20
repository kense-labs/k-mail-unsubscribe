import std;
import mail_unsubscribe from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let uris = ["https://k.io/u", "http://k.io/u"];
    let bodies = ["List-Unsubscribe=One-Click", "other"];
    let tok = mail_unsubscribe::make_token("s", "u@k.io");
    for ui in 2 {
        for bi in 2 {
            for tok_ok in 2 {
                var list = mail_unsubscribe::new_list();
                let t = if tok_ok == 1 { tok } else { tok ^ 1 };
                let r = mail_unsubscribe::unsubscribe(list, uris[ui], bodies[bi], "u@k.io", "s", t);
                let exp = ui == 0 && bi == 0 && tok_ok == 1;
                let post = if exp {
                    r.rc == 0 && list.count == 1
                } else {
                    r.rc != 0 && list.count == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
