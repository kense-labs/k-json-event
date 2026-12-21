import std;
import json_event from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for depth in 1..5 {
        for max_d in 1..5 {
            for match_ok in 2 {
                var s = str("");
                for j in depth {
                    s.append("[");
                }
                s.append("1");
                for j in depth {
                    if j == 0 && match_ok == 0 {
                        s.append("}");
                    } else {
                        s.append("]");
                    }
                }
                let expected = match_ok == 1 && depth <= max_d;
                var ev = json_event::EventStream { .. };
                let rc = json_event::transcode_events(s[..], max_d, ev);
                let actual = rc == 0;
                let post = if expected {
                    ev.count == 2 * depth + 1 && ev.max_seen_depth == depth
                        && json_event::is_balanced(ev)
                        && json_event::count_kind(ev, json_event::EV_ARR_START) == depth
                } else {
                    ev.count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
