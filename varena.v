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
	return &Arena {
		base: unsafe { malloc_noscan(cap) }
		cap: cap
	}
}

@[inline]
fn align_up(current usize, want usize) usize {
	assert want != 0 && want & (want - 1) == 0
	return unsafe { (current + want - 1) & ~(want - 1) }
}

// alloc returns aligned pointer
pub fn (mut arena Arena) alloc(want usize) !&u8 {
	current := usize(arena.base) + arena.offset
	aligned := align_up(current, want)
	padding := aligned - current
	//
	if padding > arena.cap - arena.offset {
		return error('no space left')
	}
	if want > arena.cap - arena.offset - padding {
		return error('no space left')
	}
	//
	arena.offset += padding + want
	return unsafe { &u8(aligned) }
}

// nalloc returns non-aligned pointer
pub fn (mut arena Arena) nalloc(want usize) !&u8 {
	if want > arena.cap - arena.offset {
		return error('no space left')
	}
	current := usize(arena.base) + arena.offset
	arena.offset += want
	return unsafe { &u8(current) }
}

// usage returns current size of arena
pub fn (mut arena Arena) usage() usize {
	return arena.offset
}

// free returns memory to OS
pub fn (mut arena Arena) free() {
	unsafe {
		free(arena.base)
		free(arena)
	}
}

// reset resets counter
pub fn (mut arena Arena) reset() {
	arena.offset = 0
}
