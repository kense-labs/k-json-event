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

    // Escaped string, false literal, depth/stream limits, syntax errors & diagnostics
    var ev2 = json_event::EventStream { .. };
    assert(json_event::transcode_events("{\"s\":\"a\\\"b\",\"f\":false}", 4, ev2) == 0);
    assert(json_event::transcode_events("[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]", 4, ev2) == 5);
    assert(json_event::transcode_events("[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[1]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]", 40, ev2) == 4);
    assert(json_event::transcode_events("[[[1]]]", 2, ev2) == 4);
    assert(json_event::transcode_events("\"unterm", 4, ev2) == 2);
    assert(json_event::transcode_events("@", 4, ev2) == 1);
    assert(json_event::transcode_events("", 4, ev2) == 3);
    assert(json_event::event_diagnostic(0) == "ok");
    assert(json_event::event_diagnostic(1) == "unexpected_token");
    assert(json_event::event_diagnostic(2) == "unterminated_string");
    assert(json_event::event_diagnostic(4) == "depth_exceeded");
    assert(json_event::event_diagnostic(5) == "stream_overflow");
    assert(json_event::event_kind_name(json_event::EV_OBJ_START) == "obj_start");
    assert(json_event::event_kind_name(json_event::EV_ARR_END) == "arr_end");
    assert(json_event::event_kind_name(99) == "unknown");
    assert(json_event::count_kind(ev, json_event::EV_LIT) == 2 && json_event::count_kind(ev, json_event::EV_NUM) == 1);
    assert(json_event::is_balanced(ev));
    var empty_ev = json_event::EventStream { .. };
    assert(!json_event::is_balanced(empty_ev));
    print("E2E OK");
}
