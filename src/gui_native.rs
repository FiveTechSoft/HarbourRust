// Native Windows GUI compatibility increment for HarbourBuilder.
// Only the documented subset is lowered; ordinary definitions win.
use super::*;
use std::collections::HashSet;

const API: &[(&str, &str, usize)] = &[
    ("hrguiisalive","hrgui_isalive",1),
    ("hrguiprivateformnew","hrgui_privateformnew",3),
    ("hrguirecycleprivateform","hrgui_recycleprivateform",1),
    ("ui_virtualbrowsenew","hrgui_virtualbrowsenew",5),
    ("hrguivirtualprovider","hrgui_virtualprovider",2),
    ("hrguivirtualmode","hrgui_virtualmode",1),
    ("hrguivirtualcount","hrgui_virtualcount",2),
    ("hrguivirtualrow","hrgui_virtualrow",1),
    ("hrguivirtualcol","hrgui_virtualcol",1),
    ("hrguivirtualtext","hrgui_virtualtext",2),
    ("odbcdrivers","hrgui_odbcdrivers",0), ("odbcdatasources","hrgui_odbcdatasources",0),
    ("odbcdrivercount","hrgui_odbcdrivercount",0), ("odbcdrivername","hrgui_odbcdrivername",1),
    ("odbcdatasourcecount","hrgui_odbcdatasourcecount",0), ("odbcdatasourcename","hrgui_odbcdatasourcename",1),
    ("guisettheme","hrgui_settheme",1), ("guiformtheme","hrgui_formtheme",2),
    ("ui_webviewnew","hrgui_webviewnew",5), ("ui_webviewload","hrgui_webviewload",2), ("ui_webviewloadhtml","hrgui_webviewloadhtml",3),
    ("ui_webviewgoback","hrgui_webviewgoback",1), ("ui_webviewgoforward","hrgui_webviewgoforward",1),
    ("ui_webviewreload","hrgui_webviewreload",1), ("ui_webviewstop","hrgui_webviewstop",1), ("ui_webviewevaljs","hrgui_webviewevaljs",2), ("ui_webviewevaluatejs","hrgui_webviewevaljs",2),
    ("ui_webviewgeturl","hrgui_webviewgeturl",1), ("ui_webviewcangoback","hrgui_webviewcangoback",1), ("ui_webviewcangoforward","hrgui_webviewcangoforward",1),
    ("hrguiwebviewstatus","hrgui_webviewstatus",1), ("hrguiwebviewerror","hrgui_webviewerror",1), ("hrguiweblasterror","hrgui_weblasterror",0),
    ("hrguiwebviewdemo","hrgui_webviewdemo",2), ("hrguiwebscriptstatus","hrgui_webscriptstatus",1), ("hrguiwebscriptresult","hrgui_webscriptresult",1),
    ("hrguiprintreport","hrgui_printreport",3), ("hrguiprintbrowse","hrgui_printbrowse",3),
    ("hrguibrowsedblrow","hrgui_browsedblrow",1), ("hrguibrowsedblcol","hrgui_browsedblcol",1),
    ("hrguibrowseselect","hrgui_browseselect",2), ("hrguibrowsestyle","hrgui_browsestyle",3), ("hrguibrowsecolors","hrgui_browsecolors",3),
    ("hrguibrowsesetheader","hrgui_browsesetheader",3), ("hrguibrowsegetheader","hrgui_browsegetheader",2),
    ("ui_setctrlowner","hrgui_setctrlowner",3), ("ui_getctrlowner","hrgui_getctrlowner",1),
    ("ui_getctrlpage","hrgui_getctrlpage",1), ("ui_setpendingpageowner","hrgui_setpendingpageowner",2),
    ("ui_stringgridnew","hrgui_stringgridnew",7), ("ui_gridsetcell","hrgui_gridsetcell",4), ("ui_gridgetcell","hrgui_gridgetcell",3),
    ("ui_maskeditnew","hrgui_maskeditnew",6), ("hrguimaskvalid","hrgui_maskvalid",1),
    ("ui_panelnew","hrgui_panelnew",5),
    ("ui_popupmenunew","hrgui_popupmenunew",1), ("ui_popupmenushow","hrgui_popupmenushow",1),
    ("ui_dbtextnew","hrgui_dbtextnew",6), ("ui_dbeditnew","hrgui_dbeditnew",6),
    ("ui_dbcomboboxnew","hrgui_dbcombonew",5), ("ui_dbcheckboxnew","hrgui_dbchecknew",6),
    ("hrguidbbind","hrgui_dbbind",3), ("hrguidbunbind","hrgui_dbunbind",1),
    ("hrguidbfield","hrgui_dbfield",1), ("hrguidbmode","hrgui_dbmode",1), ("hrguidbnext","hrgui_dbnext",2),
    ("hrguiactiveform","hrgui_activeform",0),
    ("hrguifindtext","hrgui_findtext",3), ("hrguireplacetext","hrgui_replacetext",4),
    ("hrguiprinttext","hrgui_printtext",2),
    ("hrguiapplyfont","hrgui_applyfont",1),
    ("hrguichoosefont","hrgui_choosefont",2), ("hrguifontpoint10","hrgui_fontpoint10",0),
    ("hrguifontcolor","hrgui_fontcolor",0), ("hrguifontstyle","hrgui_fontstyle",0),
    ("ui_formcenter","hrgui_formcenter",1), ("ui_formmaximize","hrgui_formmaximize",1), ("ui_formautolayout","hrgui_formautolayout",1),
    ("ui_formnew","hrgui_formnew",3),
    ("ui_formshow","hrgui_formshow",1), ("ui_formhide","hrgui_formhide",1),
    ("ui_formrun","hrgui_formrun",1), ("ui_formclose","hrgui_formclose",1),
    ("ui_formdestroy","hrgui_formdestroy",1),
    ("ui_labelnew","hrgui_labelnew",6), ("ui_editnew","hrgui_editnew",6), ("ui_passwordeditnew","hrgui_passwordeditnew",6),
    ("ui_memonew","hrgui_memonew",6), ("ui_buttonnew","hrgui_buttonnew",6),
    ("ui_checkboxnew","hrgui_checkboxnew",6), ("ui_radiobuttonnew","hrgui_radiobuttonnew",6),
    ("ui_groupboxnew","hrgui_groupboxnew",6), ("ui_comboboxnew","hrgui_comboboxnew",5),
    ("ui_listboxnew","hrgui_listboxnew",5),
    ("ui_browsenew","hrgui_browsenew",5), ("ui_listviewnew","hrgui_listviewnew",5),
    ("ui_progressbarnew","hrgui_progressbarnew",5), ("ui_treeviewnew","hrgui_treeviewnew",5),
    ("ui_datetimepickernew","hrgui_datetimepickernew",5), ("ui_monthcalendarnew","hrgui_monthcalendarnew",5),
    ("ui_tabcontrolnew","hrgui_tabcontrolnew",5),
    ("ui_browseaddcol","hrgui_browseaddcol",5), ("ui_browsecolcount","hrgui_browsecolcount",1),
    ("ui_browsesetcell","hrgui_browsesetcell",4), ("ui_browsegetcell","hrgui_browsegetcell",3),
    ("ui_browserefresh","hrgui_browserefresh",1), ("hrguibrowseupdate","hrgui_browseupdate",2), ("hrguiprogressset","hrgui_progressset",2),
    ("ui_getprop","hrgui_getprop",2), ("ui_setprop","hrgui_setprop",3),
    ("ui_onevent","hrgui_onevent",3),
    ("ui_comboadditem","hrgui_comboadditem",2), ("ui_combosetindex","hrgui_combosetindex",2),
    // Explicit increment-specific helpers for list boxes and errors.
    ("hrguilistadditem","hrgui_listadditem",2), ("hrguilistsetindex","hrgui_listsetindex",2),
    ("hrguierror","hrgui_error",0),
    ("hrguiformstage","hrgui_formstage",0), ("hrguiwinerror","hrgui_winerror",0), ("hrguiformargtag","hrgui_formargtag",1),
    ("msginfo","hrgui_msginfo",1), ("msgstop","hrgui_msgstop",1), ("msgyesno","hrgui_msgyesno",1),
    ("ui_formshowmodal","hrgui_formshowmodal",1),
    ("ui_formresult","hrgui_formresult",1),
    ("hrguiendmodal","hrgui_endmodal",2),
    ("ui_bitbtnnew","hrgui_bitbtnnew",6),
    ("ui_speedbtnnew","hrgui_speedbtnnew",6),
    ("ui_richeditnew","hrgui_richeditnew",5),
    ("ui_dbgridnew","hrgui_dbgridnew",5),
    ("ui_shapenew","hrgui_shapenew",5),
    ("ui_bevelnew","hrgui_bevelnew",5),
    ("hrguitrackbarnew","hrgui_trackbarnew",5),
    ("ui_combogetitem","hrgui_combogetitem",2),
    ("ui_combogetcount","hrgui_combogetcount",1),
    ("hrguicombodelete","hrgui_combodelete",2),
    ("hrguicomboclear","hrgui_comboclear",1),
    ("hrguilistgetitem","hrgui_listgetitem",2),
    ("hrguilistgetcount","hrgui_listgetcount",1),
    ("hrguilistdelete","hrgui_listdelete",2),
    ("hrguilistclear","hrgui_listclear",1),
    ("hrguibrowserowcount","hrgui_browserowcount",1),
    ("hrguibrowseclear","hrgui_browseclear",1),
    ("hrguibrowsedeleterow","hrgui_browsedeleterow",2),
    ("hrguibrowsegetselected","hrgui_browsegetselected",1),
    ("ui_browsesetcolprop","hrgui_browsesetcolprop",4),
    ("hrguitabadd","hrgui_tabadd",2),
    ("ui_tabcontrolsetsel","hrgui_tabcontrolsetsel",2),
    ("hrguitabgetsel","hrgui_tabgetsel",1),
    ("hrguitabclear","hrgui_tabclear",1),
    ("hrguitreeadd","hrgui_treeadd",3),
    ("hrguitreeselect","hrgui_treeselect",2),
    ("hrguitreeexpand","hrgui_treeexpand",2),
    ("hrguitreegetselected","hrgui_treegetselected",1),
    ("hrguitreeclear","hrgui_treeclear",1),
    ("hrguidateset","hrgui_dateset",4),
    ("hrguidateget","hrgui_dateget",1),
    ("hrguiprogressget","hrgui_progressget",1),
    ("hrguitrackset","hrgui_trackset",2),
    ("hrguitrackget","hrgui_trackget",1),
    ("hrguimove","hrgui_move",5),
    ("ui_formsetpos","hrgui_formsetpos",3),
    ("hrguifocus","hrgui_focus",1),
    ("hrguiwebserve","hrgui_webserve",2),
    ("hrguirememberuser","hrgui_rememberuser",3),
    ("hrguipasswordvisibility","hrgui_passwordvisibility",2), ("hrguibindreveal","hrgui_bindreveal",2),
    ("ui_timernew","hrgui_timernew",2),
    ("ui_menubarcreate","hrgui_menubarcreate",1),
    ("ui_menupopupadd","hrgui_menupopupadd",2),
    ("ui_menuitemaddex","hrgui_menuitemaddex",4),
    ("ui_menusepadd","hrgui_menusepadd",2),
    ("ui_statusbarcreate","hrgui_statusbarcreate",1),
    ("ui_statusbarsettext","hrgui_statusbarsettext",3),
    ("hrguistatusparts","hrgui_statusparts",2),
    ("ui_toolbarnew","hrgui_toolbarnew",1),
    ("ui_toolbtnadd","hrgui_toolbtnadd",3),
    ("ui_toolbtnaddsep","hrgui_toolbtnaddsep",1),
    ("ui_toolbtnonclick","hrgui_toolbtnonclick",3),
    ("ui_imagenew","hrgui_imagenew",5),
    ("hrguiimageload","hrgui_imageload",2), ("hrguiimageclear","hrgui_imageclear",1),
    ("hrguiupdownnew","hrgui_updownnew",5), ("hrguiupdownrange","hrgui_updownrange",3),
    ("hrguiupdownset","hrgui_updownset",2), ("hrguiupdownget","hrgui_updownget",1),
    ("hrguiopenfile","hrgui_openfile",1), ("hrguisavefile","hrgui_savefile",1), ("hrguichoosecolor","hrgui_choosecolor",1),
];
thread_local! {
    // Only literal arguments directly consumed by native event registration.
    // General Eval/returned blocks remain under the original escape checks.
    static EVENT_LITERALS: std::cell::RefCell<std::collections::HashMap<usize, HashSet<String>>> = Default::default();
    static SCOPED_EVENTS: std::cell::RefCell<HashSet<usize>> = Default::default();
    static ACTION_CHECK: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}
// Event-only expression effects. The caller restores the flag on every
// Result path, so ordinary comma expressions retain their original rules.
pub(crate) fn in_action() -> bool { ACTION_CHECK.with(|v| v.get()) }
pub(crate) fn action_check<T>(enabled: bool, f: impl FnOnce() -> T) -> T {
    let old = ACTION_CHECK.with(|v| v.replace(enabled));
    let result = f();
    ACTION_CHECK.with(|v| v.set(old));
    result
}
pub(crate) fn action_effect(e: &Expr, ty: Ty) -> bool {
    in_action() && matches!(ty, Ty::Dyn | Ty::Obj(_))
        && matches!(e, Expr::Call(..) | Expr::Send(..))
}
pub(crate) fn event_literal(id: usize) -> bool {
    EVENT_LITERALS.with(|v| v.borrow().contains_key(&id))
}
pub(crate) fn local_capture(id: usize, name: &str) -> bool {
    EVENT_LITERALS.with(|v| v.borrow().get(&id).is_some_and(|names| names.contains(name)))
}
pub(crate) fn scoped_event(id: usize) -> bool {
    SCOPED_EVENTS.with(|v| v.borrow().contains(&id))
}
pub(crate) fn mark_scoped(id: usize) {
    SCOPED_EVENTS.with(|v| { v.borrow_mut().insert(id); });
}
thread_local! { static ACTIVE: std::cell::Cell<bool> = std::cell::Cell::new(false); }
pub(crate) fn active() -> bool { ACTIVE.with(|v|v.get()) }
fn public(name:&str)->Option<&'static str>{
    API.iter().find(|(n,_,_)|*n==name).map(|(_,i,_)|*i)
}
// Shared callback ABI contract for parameter inference and type checking.
pub(crate) fn callback_argument(name: &str, index: usize) -> bool {
    (matches!(name, "hrgui_onevent" | "hrgui_toolbtnonclick") && index == 2)
        || (name == "hrgui_menuitemaddex" && index == 3)
        || (name == "hrgui_virtualprovider" && index == 1)
}

pub(crate) fn arity(name:&str)->Option<usize>{
    if !active(){return None;}
    API.iter().find(|(_,i,_)|*i==name).map(|(_,_,a)|*a)
}
pub(crate) fn register_names(names:&mut HashSet<String>){
    if active(){names.extend(API.iter().map(|(_,i,_)|(*i).to_owned()));}
}
pub(crate) fn runtime()->&'static str { concat!(include_str!("hrgui_win.s"), "\n", include_str!("hrweb_win.s")) }
// Self in a directly registered event is a borrowed receiver of the live
// method activation. Lower to the existing scoped LOCAL capture path;
// do not give ordinary/escaping blocks a new lifetime or change the ABI.
fn lower_event_self(f: &mut Func) {
    let mut nested = HashSet::new();
    let mut names: HashSet<String> = f.params.iter().cloned().collect();
    visit_stmts_ref(&f.stmts, &mut |s| {
        if let Stmt::Local(_, name, _) | Stmt::Static(_, name, _) = s {
            names.insert(name.clone());
        }
    }, &mut |e| {
        if let Expr::BlockLit(_, _, body) = e {
            for x in body {
                visit_expr_ref(x, &mut |x| {
                    if let Expr::BlockLit(id, ..) = x { nested.insert(*id); }
                });
            }
        }
    });
    visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
        let mut refs = Vec::new();
        free_vars(e, &mut refs);
        names.extend(refs);
    });
    let mut alias = "__hr_gui_receiver".to_string();
    while names.contains(&alias) { alias.push('_'); }
    let mut first_line = None;
    visit_stmts_mut(&mut f.stmts, &mut |e, ln| {
        if let Expr::Call(name, args) = e {
            for (i, a) in args.iter_mut().enumerate() {
                if !callback_argument(name, i) { continue; }
                if let Expr::BlockLit(id, ps, body) = a {
                    if !ps.is_empty() || nested.contains(id) { continue; }
                    let mut has_nested = false;
                    for x in body.iter() {
                        visit_expr_ref(x, &mut |x| {
                            has_nested |= matches!(x, Expr::BlockLit(..));
                        });
                    }
                    if has_nested { continue; }
                    for x in body.iter_mut() {
                        visit_expr_mut(x, ln, &mut |x, _| {
                            let replacement = match x {
                                Expr::SelfObj => Some(Expr::Var(alias.clone())),
                                Expr::SelfGet(member) => Some(Expr::Send(
                                    Box::new(Expr::Var(alias.clone())), member.clone(), Vec::new())),
                                _ => None,
                            };
                            if let Some(replacement) = replacement {
                                *x = replacement;
                                first_line.get_or_insert(ln);
                            }
                        });
                    }
                }
            }
        }
    });
    if let Some(ln) = first_line {
        f.stmts.insert(0, Stmt::Local(ln, alias, Expr::SelfObj));
    }
}

pub(crate) fn lower(p:&mut Prog, windows:bool, unsupported:bool)->Result<(),String>{
    ACTIVE.with(|v|v.set(false));
    EVENT_LITERALS.with(|v|v.borrow_mut().clear());
    SCOPED_EVENTS.with(|v|v.borrow_mut().clear());
    let declared:HashSet<String>=p.funcs.iter().map(|f|f.name.clone())
        .chain(p.classes.iter().map(|c|c.name.clone()))
        .chain(p.externs.iter().map(|(_,n)|n.clone())).collect();
    let mut used=false;
    let mut reserved=declared.iter().any(|n|n.starts_with("hrgui_"));
    for f in p.funcs.iter().chain(p.methods.iter().map(|m|&m.f)){
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{
            if let Expr::Call(n,_) = e {
                used |= public(n).is_some() && !declared.contains(n);
                reserved |= n.starts_with("hrgui_");
            }
        });
    }
    if !used{return Ok(());}
    if reserved{return Err("reserved native GUI symbol hrgui_*".into());}
    if !windows || unsupported{return Err("HarbourBuilder native GUI increment requires Windows x64 internal PE output".into());}
    if !p.externs.is_empty(){return Err("native GUI cannot yet mix explicit EXTERNAL extensions".into());}
    for f in p.funcs.iter_mut().chain(p.methods.iter_mut().map(|m|&mut m.f)){
        visit_stmts_mut(&mut f.stmts,&mut |e,_|{
            if let Expr::Call(n,_) = e {
                if !declared.contains(n){
                    if let Some(i)=public(n){*n=i.into();}
                }
            }
        });
    }
    for m in &mut p.methods { lower_event_self(&mut m.f); }
    let mut exceptional = false;
    for f in p.funcs.iter().chain(p.methods.iter().map(|m|&m.f)) {
        visit_stmts_ref(&f.stmts, &mut |s| {
            exceptional |= matches!(s, Stmt::Try(..) | Stmt::Break(..));
        }, &mut |_| {});
    }
    for f in p.funcs.iter().chain(p.methods.iter().map(|m|&m.f)) {
        let locals: HashSet<String> = if exceptional { HashSet::new() } else {
            f.stmts.iter().filter_map(|s| match s {
                Stmt::Local(_, n, _) => Some(n.clone()),
                _ => None
            }).collect()
        };
        // Do not admit blocks registered from inside another block: the
        // descriptor would refer to an already returned callback frame.
        let mut nested = HashSet::new();
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            if let Expr::BlockLit(_, _, body) = e {
                for x in body {
                    visit_expr_ref(x, &mut |x| {
                        if let Expr::BlockLit(id, ..) = x { nested.insert(*id); }
                    });
                }
            }
        });
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            if let Expr::Call(n, args) = e {
                for (i, a) in args.iter().enumerate() {
                    if callback_argument(n, i) {
                        if let Expr::BlockLit(id, ps, _) = a {
                            if ps.is_empty() && !nested.contains(id) {
                                EVENT_LITERALS.with(|v| { v.borrow_mut().insert(*id, locals.clone()); });
                            }
                        }
                    }
                }
            }
        });
    }
    ACTIVE.with(|v|v.set(true));
    Ok(())
}
#[cfg(test)]
mod tests{
    use super::*;
    #[test]
    fn fix07_direct_event_self_is_scoped_local() {
        let block = |id| Expr::BlockLit(id, vec![], vec![
            Expr::Send(Box::new(Expr::SelfObj), "tick".into(), vec![]),
            Expr::SelfGet("counter".into()), Expr::Int("0".into())]);
        let mut f = Func { init: false, name: "probe__run".into(), params: vec![],
            ret: None, dyn_names: HashSet::new(), stmts: vec![
                Stmt::Local(1, "__hr_gui_receiver".into(), Expr::Int("7".into())),
                Stmt::CallStmt(2, Expr::Call("hrgui_onevent".into(),
                    vec![Expr::Int("1".into()), Expr::Str("OnClick".into()), block(1)])),
                Stmt::CallStmt(3, Expr::Call("eval".into(), vec![block(2)])),
            ] };
        lower_event_self(&mut f);
        let alias = match &f.stmts[0] {
            Stmt::Local(_, alias, Expr::SelfObj) => alias.clone(),
            _ => panic!("missing scoped receiver"),
        };
        assert_ne!(alias, "__hr_gui_receiver");
        let mut native_has_self = false;
        let mut native_uses_alias = false;
        let mut eval_has_self = false;
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            if let Expr::BlockLit(id, _, body) = e {
                for x in body {
                    visit_expr_ref(x, &mut |x| {
                        if *id == 1 {
                            native_has_self |= matches!(x, Expr::SelfObj | Expr::SelfGet(_));
                            native_uses_alias |= matches!(x, Expr::Var(n) if n == &alias);
                        } else {
                            eval_has_self |= matches!(x, Expr::SelfObj | Expr::SelfGet(_));
                        }
                    });
                }
            }
        });
        assert!(!native_has_self && native_uses_alias && eval_has_self);
    }
    #[test]
    fn declarative_vmysl_preserves_native_gui_statements(){
        let root = env!("CARGO_MANIFEST_DIR");
        let units = ["vmysl.prg", "login.prg", "menu.prg", "conexion.prg", "visor.prg"];
        let mut expanded = String::new();
        for unit in units {
            let path = format!("{}/proyectos/VMYSL_HarbourRust/{}", root, unit);
            let mut pp = super::super::pp::Pp::new(vec![format!("{}/gui", root)], true);
            super::super::pp::process(&path, &mut pp, &mut expanded, 0).unwrap();
        }
        let lower = expanded.to_ascii_lowercase();
        assert!(!lower.contains("define dialog"));
        assert!(!lower.contains("activate dialog"));
        assert!(!lower.contains("password reveal"));
        assert!(!lower.contains("on change"));
        assert!(lower.contains("hrguibindreveal"));
        assert!(lower.contains("ui_menuitemaddex"));
        assert!(lower.contains("basechanged"));
        assert!(lower.contains("tablechanged"));
    }
    #[test]
    fn all_gui_entrypoints_assemble(){
        ACTIVE.with(|v|v.set(true));
        let mut asm=String::from(".text\n.globl _start\n_start:\n");
        for (_,n,_) in API {asm.push_str(&format!("call hbc_fn_{}\n",n));}
        asm.push_str("call hrgui_detach_frame\ncall ExitProcess\nhbc_strcpy:\nret\nhbc_alloc:\nret\n");
        asm.push_str(runtime());
        assert!(super::super::hasm::assemble_pe(&asm).is_ok());
        assert!(super::super::hasm::assemble_pe(&super::super::prune::prune(&asm)).is_ok());
    }
}
