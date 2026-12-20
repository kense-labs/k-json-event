import std;
import json_event from "..";

fn main() {
    var ev = json_event::EventStream { .. };
    let rc = json_event::transcode_events("{\"a\":[1,true,null]}", 4, ev);
    assert(rc == 0 && ev.count == 8 && ev.max_seen_depth == 2);
    assert(ev.kinds[0] == 1 && ev.kinds[2] == 3 && ev.kinds[7] == 2);

    // Mismatched delimiter rejected
    let rc_m = json_event::transcode_events("{\"a\":[1}}", 4, ev);
    assert(rc_m == 3 && json_event::event_diagnostic(rc_m) == "mismatched_delimiter");
    assert(ev.count == 8);
    print("E2E OK");
}
