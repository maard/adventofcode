package basenum

// numbers of given base/length

import "core:mem"

BaseNum :: struct{
    base: int,
    max_len: int,
    current_len: int,
    data: []int,
}

new :: proc(base, max_len: int) -> (BaseNum) {
    return BaseNum{
        base = base,
        max_len = max_len,
        current_len = 1,
        data = make([]int, max_len)
    }
}

inc :: proc(bn: ^BaseNum) -> (overflow: bool) {
    for i in 0..<bn.max_len {
        bn.data[i] += 1
        if bn.data[i] < bn.base { return false }
        bn.data[i] = 0
        bn.current_len = max(bn.current_len, i + 2)
    }
    return true
}

reset :: proc(bn: ^BaseNum) {
    bn.current_len = 1
    mem.zero_slice(bn.data)
}