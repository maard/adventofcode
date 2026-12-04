package coord

pack :: #force_inline proc(x, y: int) -> u64 {
    return u64((u64(u32(x)) << 32) | u64(u32(y)))
}

unpack :: #force_inline proc(v: u64) -> (x, y: int) {
    x = int(i32(u32(v >> 32)))
    y = int(i32(u32(v)))
    return
}