use std::hint::black_box;
#[inline(never)] fn f(x:i64)->i64{ x.wrapping_add(1) }
#[inline(never)] fn kern()->i64{ let mut s:i64=0; for i in 1..=black_box(20000000i64){ s=s.wrapping_add(f(black_box(i))); } s }
fn main(){ println!("{}",kern()); }
