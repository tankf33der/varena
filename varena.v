module varena

#include <sys/mman.h>

fn C.mmap(addr voidptr, len usize, prot i32, flags i32, fd i32, offset i64) voidptr
fn C.munmap(addr voidptr, len usize) i32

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
	p := unsafe {
		C.mmap(0, cap, C.PROT_READ | C.PROT_WRITE, C.MAP_ANONYMOUS | C.MAP_PRIVATE, -1,
			0)
	}
	if p == &u8(C.MAP_FAILED) {
		return error('arena: mmap failed')
	}
	return &Arena{
		base: p
		cap:  cap
	}
}

// alloc returns a pointer aligned to `align` (power of two).
// Bump is rounded up to `align` as well: alloc(1, 8) → XPPPPPPP, offset += 8.
@[inline]
pub fn (mut arena Arena) alloc(want usize, align usize) !&u8 {
	if align == 0 || align & (align - 1) != 0 {
		return error('wrong align')
	}
	base := usize(voidptr(arena.base))
	current := base + arena.offset
	// start-align the pointer
	start := (current + align - 1) & ~(align - 1)
	padding := start - current
	// end-align: data + pad so the region size is a multiple of align
	rounded := (want + align - 1) & ~(align - 1)
	remaining := arena.cap - arena.offset
	if padding > remaining || rounded > remaining - padding {
		return error('no space left')
	}
	arena.offset += padding + rounded
	return unsafe { &u8(voidptr(start)) }
}

// nalloc returns non-aligned pointer
@[inline]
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
		C.munmap(arena.base, arena.cap)
	}
}

// reset resets offset
pub fn (mut arena Arena) reset() {
	arena.offset = 0
}
