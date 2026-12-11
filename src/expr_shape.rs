// Expression-shape helpers, extracted from hbc.rs in round 28 (2026-12-08).
// Same method as rounds 14-27: cell_path, cell_increment,
// standard_date_mask, set_date_mask_call and strformat_parts moved verbatim,
// comments included. Free variables are only Expr and the INTERNAL_CELL_INC
// const (kept in hbc.rs, used via super::); no Ty, no thread-locals, no
// compiler-global state. Callers use the qualified path expr_shape::...
// (repo convention).
use super::{Expr, INTERNAL_CELL_INC};

pub(crate) fn cell_path(e:&Expr)->Option<(&str,Vec<&Expr>)>{match e{Expr::Index(v,a)=>Some((v,vec![a])),Expr::Index2(v,a,b)=>Some((v,vec![a,b])),Expr::Index3(v,a,b,c)=>Some((v,vec![a,b,c])),Expr::Index4(v,a,b,c,d)=>Some((v,vec![a,b,c,d])),_=>None}}
pub(crate) fn cell_increment(e:Expr,delta:i8,pre:bool)->Expr {Expr::Call(INTERNAL_CELL_INC.to_string(),vec![e,Expr::Int(delta.to_string()),Expr::Log(pre)])}

// Bounded public Set date-format masks, matched without case folding output.
pub(crate) fn standard_date_mask(e:&Expr)->Option<(usize,bool)> {
 let Expr::Str(mask)=e else{return None};
 let mask=mask.to_ascii_lowercase();
 for (i,family) in ["yyy/mm/ddd","yy/mm/ddd","yyyy/mm/ddd","yyy/m/d/yyy","yy/m/d/yyy","yyyy/m/d/yyy","m/d/y/m/d","m/d/yy/m/d","m/d/yyyy/m/d","mmmm/ddddd","yymmmm/ddddd","yyyymmmm/ddddd","mmmmm/dd","yymmmmm/dd","yyyymmmmm/dd","yyy-mm-dd","yy-mm-dd","yyyy-mm-dd"].iter().enumerate(){if mask==*family{return Some((9+i/3,i%3==2));}}

 if mask=="ddd/mmm/yy" {return Some((8,false));}
 if mask=="ddd/mmm/yyyy" {return Some((8,true));}
 for (fmt,short) in ["mm/dd/yy","yy.mm.dd","dd/mm/yy","dd.mm.yy","dd-mm-yy","mm-dd-yy","yy/mm/dd","yy/dd/mm"].iter().enumerate(){
  if mask==*short{return Some((fmt,false));}
  if mask==short.replace("yy","yyyy"){return Some((fmt,true));}
 }
 None
}
pub(crate) fn set_date_mask_call(args:&[Expr])->bool {matches!(args.first(),Some(Expr::Int(v))if v=="4")}

// Parse only the measured literal %s / %% subset. Each part precedes
// one substitution; the final part is the trailing literal.
pub(crate) fn strformat_parts(e:&Expr)->Option<Vec<String>> {
    let Expr::Str(s)=e else{return None};
    let mut parts=vec![String::new()];let mut chars=s.chars();
    while let Some(c)=chars.next(){
        if c!='%' {parts.last_mut()?.push(c);continue;}
        match chars.next()? {'%'=>parts.last_mut()?.push('%'),'s'=>parts.push(String::new()),_=>return None}
    }
    Some(parts)
}
