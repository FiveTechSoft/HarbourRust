use std::hint::black_box;
#[inline(never)] fn kern()->i64{ let mut s:i64=0; for i in 1..=black_box(50000000i64){ let i=black_box(i); s=s.wrapping_add(i).wrapping_sub((i-1).wrapping_mul(2)); } s }
fn main(){ println!("{}",kern()); }
