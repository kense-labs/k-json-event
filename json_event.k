namespace json_event;

import std;
import .internal.json_event_core;

const EV_OBJ_START: i64 = 1;
const EV_OBJ_END:   i64 = 2;
const EV_ARR_START: i64 = 3;
const EV_ARR_END:   i64 = 4;
const EV_STR:       i64 = 5;
const EV_NUM:       i64 = 6;
const EV_LIT:       i64 = 7;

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

inline fn event_kind_name(kind: i64) -> const u8[:] {
    if kind == EV_OBJ_START { return "obj_start"; }
    if kind == EV_OBJ_END { return "obj_end"; }
    if kind == EV_ARR_START { return "arr_start"; }
    if kind == EV_ARR_END { return "arr_end"; }
    if kind == EV_STR { return "string"; }
    if kind == EV_NUM { return "number"; }
    if kind == EV_LIT { return "literal"; }
    return "unknown";
}

fn count_kind(ev: EventStream&, kind: i64) -> i64 {
    var total: i64 = 0;
    for i in ev.count {
        if ev.kinds[i & 63] == kind {
            total += 1;
        }
    }
    return total;
}

fn is_balanced(ev: EventStream&) -> bool {
    if ev.count == 0 {
        return false;
    }
    var objs: i64 = 0;
    var arrs: i64 = 0;
    for i in ev.count {
        let k = ev.kinds[i & 63];
        if k == EV_OBJ_START { objs += 1; }
        else if k == EV_OBJ_END { objs -= 1; }
        else if k == EV_ARR_START { arrs += 1; }
        else if k == EV_ARR_END { arrs -= 1; }
        if objs < 0 || arrs < 0 {
            return false;
        }
    }
    return objs == 0 && arrs == 0;
}

fn transcode_into(src: const u8[:], max_depth: i64, next: EventStream&, err_pos: i64&) -> i64 {
    var stack: u8[32] = [0; 32];
    var depth: i64    = 0;
    var p:     i64    = 0;
    let n = src.len;
    while p < n {
        let b = src[p];
        if json_event_core::is_ws(b) || b == 44 || b == 58 {
            p += 1;
            continue;
        }
        if next.count >= 64 {
            err_pos = p;
            return 5;
        }
        if b == 123 || b == 91 {
            if depth >= 32 {
                err_pos = p;
                return 4;
            }
            stack[depth & 31] = if b == 123 { 125 } else { 93 };
            depth += 1;
            if depth > next.max_seen_depth {
                next.max_seen_depth = depth;
            }
            if depth > max_depth {
                err_pos = p;
                return 4;
            }
            next.kinds[next.count & 63] = if b == 123 { EV_OBJ_START } else { EV_ARR_START };
            next.count += 1;
            p += 1;
        } else if b == 125 || b == 93 {
            if depth == 0 || stack[(depth - 1) & 31] != b {
                err_pos = p;
                return 3;
            }
            depth -= 1;
            next.kinds[next.count & 63] = if b == 125 { EV_OBJ_END } else { EV_ARR_END };
            next.count += 1;
            p += 1;
        } else if b == 34 {
            p += 1;
            while p < n && src[p] != 34 {
                if src[p] == 92 && p + 1 < n {
                    p += 2;
                } else {
                    p += 1;
                }
            }
            if p >= n {
                err_pos = p;
                return 2;
            }
            p += 1;
            next.kinds[next.count & 63] = EV_STR;
            next.count += 1;
        } else if json_event_core::is_num_char(b) {
            while p < n && json_event_core::is_num_char(src[p]) {
                p += 1;
            }
            next.kinds[next.count & 63] = EV_NUM;
            next.count += 1;
        } else if b == 116 && p + 4 <= n && src[p..p + 4] == "true" {
            p += 4;
            next.kinds[next.count & 63] = EV_LIT;
            next.count += 1;
        } else if b == 102 && p + 5 <= n && src[p..p + 5] == "false" {
            p += 5;
            next.kinds[next.count & 63] = EV_LIT;
            next.count += 1;
        } else if b == 110 && p + 4 <= n && src[p..p + 4] == "null" {
            p += 4;
            next.kinds[next.count & 63] = EV_LIT;
            next.count += 1;
        } else {
            err_pos = p;
            return 1;
        }
    }
    if depth != 0 || next.count == 0 {
        err_pos = p;
        return 3;
    }
    return 0;
}

fn transcode_events(src: const u8[:], max_depth: i64, out: EventStream&) -> i64 {
    if out.count == 0 {
        var ep: i64 = 0;
        let rc = transcode_into(src, max_depth, out, ep);
        if rc != 0 {
            out.count = 0;
            out.max_seen_depth = 0;
            out.error_pos = ep;
        }
        return rc;
    }
    var next = EventStream { .. };
    var ep: i64 = 0;
    let rc = transcode_into(src, max_depth, next, ep);
    if rc != 0 {
        out.error_pos = ep;
        return rc;
    }
    out = next;
    return 0;
}
