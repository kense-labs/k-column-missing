import std;
import column_missing from "..";

fn main() {
    var vs: i64[3] = [0, 10, 0];
    // row 0=NULL, row 1=10, row 2=NULL
    let r = column_missing::fill_null(vs[..], 2, 3, 2, 0);
    assert(r.ok && r.filled == 1 && r.remaining_nulls == 1 && vs[2] == 10 && r.sum_after == 20);

    let bad = column_missing::fill_null(vs[..], 2, 3, 9, 0);
    assert(!bad.ok && bad.rc == 1);
    assert(column_missing::missing_diagnostic(bad.rc) == "unsupported fill mode (1=const, 2=ffill)");
    // edge coverage
    var vs_c: i64[3] = [0, 10, 0];
    let rc_const = column_missing::fill_null(vs_c[..], 2, 3, 1, 7);
    assert(rc_const.ok && rc_const.filled == 2 && rc_const.remaining_nulls == 0 && vs_c[0] == 7 && vs_c[2] == 7 && rc_const.sum_after == 24);
    print("E2E OK");
}
