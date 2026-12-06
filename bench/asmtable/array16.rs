use std::hint::black_box;
#[inline(never)] fn kern()->i64{ let mut a:[i64;16]=[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16]; let mut s:i64=0;
 for _ in 0..black_box(3000000i64){ black_box(&mut a); for j in 0..16usize { a[j]=a[j].wrapping_add(j as i64+1); s=s.wrapping_add(a[j]); } } s }
fn main(){ println!("{}",kern()); }
