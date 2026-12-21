namespace column_missing;

import std;
import .internal.column_missing_core;

struct FillReport {
    ok:              bool = false,
    rc:              i64  = 0,
    filled:          i64  = 0,
    remaining_nulls: i64  = 0,
    sum_after:       i64  = 0,
}

inline fn missing_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "unsupported fill mode (1=const, 2=ffill)";
}

inline fn fill_null(vals: i64[:], valid_mask: i64, n: i64, mode: i64, fill_val: i64) -> FillReport {
    if !column_missing_core::valid_strategy(mode) || n <= 0 || n > 16 || n > vals.len {
        return FillReport { ok: false, rc: 1, .. };
    }
    var filled:   i64 = 0;
    var rem_null: i64 = 0;
    var has_prev = false;
    var prev_v: i64 = 0;
    var total:  i64 = 0;
    for i in 0..n {
        let valid = (valid_mask & (1 << i)) != 0;
        if valid {
            has_prev = true;
            prev_v = vals[i];
            total += vals[i];
        } else if mode == 1 {
            vals[i] = fill_val;
            filled += 1;
            total += fill_val;
        } else if !valid && has_prev {
            vals[i] = prev_v;
            filled += 1;
            total += prev_v;
        } else {
            rem_null += 1;
        }
    }
    return FillReport { ok: true, rc: 0, filled: filled, remaining_nulls: rem_null, sum_after: total };
}
