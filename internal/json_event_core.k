namespace json_event_core;

import std;

inline fn is_ws(b: u8) -> bool {
    return b == 32 || b == 9 || b == 10 || b == 13;
}

inline fn is_num_char(b: u8) -> bool {
    return (b >= 48 && b <= 57) || b == 45 || b == 46;
}
