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
	return &Arena{
		base: unsafe { malloc_noscan(cap) }
		cap:  cap
	}
}

@[inline]
fn align_up(current usize, align usize) !usize {
	if align != 0 && align & (align - 1) != 0 {
		return error('wrong align')
	}
	return unsafe { (current + align - 1) & ~(align - 1) }
}

// alloc returns aligned pointer for align
pub fn (mut arena Arena) alloc(want usize, align usize) !&u8 {
	current := usize(voidptr(arena.base)) + arena.offset
	aligned := align_up(current, align)!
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
	return unsafe { &u8(voidptr(aligned)) }
}

// nalloc returns non-aligned pointer
pub fn (mut arena Arena) nalloc(want usize) !&u8 {
	if want > arena.cap - arena.offset {
		return error('no space left')
	}
	current := usize(voidptr(arena.base)) + arena.offset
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
	}
}

// reset resets offset
pub fn (mut arena Arena) reset() {
	arena.offset = 0
}
