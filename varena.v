module varena

pub struct Arena {
mut:
	base   &u8 = unsafe { nil }
	cap    usize
	offset usize
}

pub fn new(cap usize) !&Arena {
	if cap == 0 {
		return error('arena: zero size')
	}
}
