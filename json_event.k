namespace json_event;

import std;
import .internal.json_event_core;

// Event kinds: 1=OBJ_START 2=OBJ_END 3=ARR_START 4=ARR_END 5=STR 6=NUM 7=LIT
struct EventStream {
    kinds:          i64[64] = [0; 64],
    count:          i64     = 0,
    max_seen_depth: i64     = 0,
    error_pos:      i64     = 0,
}

inline fn event_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "unexpected_token";
    }
    if rc == 2 {
        return "unterminated_string";
    }
    if rc == 3 {
        return "mismatched_delimiter";
    }
    if rc == 4 {
        return "depth_exceeded";
    }
    return "stream_overflow";
}

fn transcode_events(src: const u8[:], max_depth: i64, out: EventStream&) -> i64 {
    var next = EventStream { .. };
    var stack: u8[32] = [0; 32];
    var depth: i64    = 0;
    var p:     i64    = 0;
    while p < src.len {
        let b = src[p];
        if json_event_core::is_ws(b) || b == 44 || b == 58 {
            p += 1;
            continue;
        }
        if next.count >= 64 {
            out.error_pos = p;
            return 5;
        }
        if b == 123 || b == 91 {
            if depth >= 32 {
                out.error_pos = p;
                return 4;
            }
            stack[(depth) & 31] = if b == 123 { 125 } else { 93 };
            depth += 1;
            if depth > next.max_seen_depth {
                next.max_seen_depth = depth;
            }
            if depth > max_depth {
                out.error_pos = p;
                return 4;
            }
            next.kinds[(next.count) & 63] = if b == 123 { 1 } else { 3 };
            next.count += 1;
            p += 1;
        } else if b == 125 || b == 93 {
            if depth == 0 || stack[(depth - 1) & 31] != b {
                out.error_pos = p;
                return 3;
            }
            depth -= 1;
            next.kinds[(next.count) & 63] = if b == 125 { 2 } else { 4 };
            next.count += 1;
            p += 1;
        } else if b == 34 {
            p += 1;
            while p < src.len && src[p] != 34 {
                if src[p] == 92 && p + 1 < src.len {
                    p += 2;
                } else {
                    p += 1;
                }
            }
            if p >= src.len {
                out.error_pos = p;
                return 2;
            }
            p += 1;
            next.kinds[(next.count) & 63] = 5;
            next.count += 1;
        } else if json_event_core::is_num_char(b) {
            while p < src.len && json_event_core::is_num_char(src[p]) {
                p += 1;
            }
            next.kinds[(next.count) & 63] = 6;
            next.count += 1;
        } else if starts_with(src[p..], "true") {
            p += 4;
            next.kinds[(next.count) & 63] = 7;
            next.count += 1;
        } else if starts_with(src[p..], "false") {
            p += 5;
            next.kinds[(next.count) & 63] = 7;
            next.count += 1;
        } else if starts_with(src[p..], "null") {
            p += 4;
            next.kinds[(next.count) & 63] = 7;
            next.count += 1;
        } else {
            out.error_pos = p;
            return 1;
        }
    }
    if depth != 0 || next.count == 0 {
        out.error_pos = p;
        return 3;
    }
    out = next;
    return 0;
}
