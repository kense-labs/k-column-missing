import std;
import column_missing from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for mode in 0..4 {
        for vm in 0..8 {
            var vs: i64[3] = [1, 2, 3];
            let exp = mode == 1 || mode == 2;
            var wf:   i64 = 0;
            var wrn:  i64 = 0;
            var wsum: i64 = 0;
            if exp {
                var hp = false;
                var pv: i64 = 0;
                for i in 0..3 {
                    let v = i + 1;
                    if (vm & (1 << i)) != 0 { hp = true; pv = v; wsum += v; }
                    else if mode == 1 { wf += 1; wsum += 9; }
                    else if hp { wf += 1; wsum += pv; }
                    else { wrn += 1; }
                }
            }
            let r = column_missing::fill_null(vs[..], vm, 3, mode, 9);
            let post = if exp { r.rc == 0 && r.filled == wf && r.remaining_nulls == wrn && r.sum_after == wsum } else { r.rc > 0 && r.filled == 0 };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
