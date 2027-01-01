// Linux-host ABI smoke test: fake the Win64 exports, run the actual runtime
// machine code under SysV test driver. This is NOT a Windows UI test.
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
typedef uint64_t U;
typedef uint16_t W;
typedef struct { U tag, val; } Cell;
#define MS __attribute__((ms_abi))
#define FN(x) extern void hbc_fn_hrgui_##x(void)
FN(webviewnew); FN(webviewload); FN(webviewloadhtml); FN(webviewstatus); FN(webviewerror); FN(weblasterror); FN(webviewdemo); FN(webviewgoback); FN(webviewgoforward); FN(webviewreload); FN(webviewstop); FN(webviewgeturl); FN(webviewcangoback); FN(webviewcangoforward); FN(webviewevaljs); FN(webscriptstatus); FN(webscriptresult);
FN(settheme); FN(formtheme);
FN(odbcdrivers); FN(odbcdatasources); FN(odbcdrivercount); FN(odbcdrivername); FN(odbcdatasourcecount); FN(odbcdatasourcename);
FN(browsedblrow); FN(browsedblcol); FN(browseupdate); FN(browserefresh); FN(printreport); FN(printbrowse); FN(browseselect); FN(browsegetselected); FN(browsestyle); FN(browsecolors); FN(browsesetheader); FN(browsegetheader);
FN(panelnew); FN(dbtextnew); FN(dbeditnew); FN(dbcombonew); FN(dbchecknew); FN(dbbind); FN(dbunbind); FN(dbfield); FN(dbmode); FN(dbnext); FN(activeform); FN(findtext); FN(replacetext); FN(choosefont); FN(fontpoint10); FN(fontcolor); FN(fontstyle); FN(applyfont); FN(printtext); FN(popupmenunew); FN(popupmenushow);
FN(rememberuser); FN(bindreveal); FN(formnew); FN(formshow); FN(formcenter); FN(formmaximize); FN(formautolayout); FN(groupboxnew); FN(formstage); FN(winerror); FN(formargtag); FN(labelnew); FN(editnew); FN(passwordeditnew); FN(passwordvisibility); FN(buttonnew); FN(checkboxnew);
FN(comboboxnew); FN(listboxnew); FN(setprop); FN(getprop); FN(onevent);
FN(privateformnew); FN(recycleprivateform); FN(isalive); FN(formrun); FN(formclose); FN(error); FN(comboadditem); FN(combosetindex);
FN(virtualbrowsenew); FN(virtualprovider); FN(virtualmode); FN(virtualcount); FN(virtualrow); FN(virtualcol); FN(virtualtext);
FN(msginfo); FN(msgstop); FN(msgyesno); FN(browsenew); FN(browseaddcol); FN(browsecolcount); FN(browsesetcell); FN(browsegetcell);
FN(formshowmodal); FN(formresult); FN(endmodal); FN(timernew); FN(menubarcreate); FN(menupopupadd); FN(menuitemaddex); FN(menusepadd);
FN(treeviewnew); FN(treeadd); FN(treeselect); FN(treegetselected); FN(treeclear); FN(treeexpand);
FN(tabcontrolnew); FN(tabadd); FN(tabcontrolsetsel); FN(tabgetsel); FN(tabclear); FN(setctrlowner); FN(getctrlowner); FN(getctrlpage); FN(setpendingpageowner); FN(stringgridnew); FN(gridsetcell); FN(gridgetcell); FN(maskeditnew); FN(maskvalid);
FN(datetimepickernew); FN(monthcalendarnew); FN(dateset); FN(dateget);
FN(combogetitem); FN(combogetcount); FN(combodelete); FN(comboclear); FN(progressbarnew); FN(progressset); FN(progressget);
FN(statusbarcreate); FN(statusbarsettext); FN(statusparts); FN(toolbarnew); FN(toolbtnadd); FN(toolbtnaddsep); FN(toolbtnonclick);
FN(openfile); FN(savefile); FN(choosecolor); FN(imagenew); FN(imageload); FN(imageclear); FN(dbgridnew); FN(browserowcount); FN(browsedeleterow); FN(browseclear); FN(browsesetcolprop); FN(move);
extern Cell invoke_gui(void (*fn)(void), U n, const Cell *args);
#define NUM(x) ((Cell){0,(U)(x)})
#define BOOL(x) ((Cell){3,(U)(x)})
static U count, shown, clicks, target, idx, columns, rows, timer_id, menu_cmd, change_target, toolbar_cmd;
static U redraw_off, redraw_on;
static U panel_target, panel_hits, root_id;
static U popup_hits, popup_cancel, print_mode, print_calls, print_frees, print_aborts, print_dc_deleted, popup_destroyed;
static U timer_hits, menu_hits, change_hits, toolbar_hits, modal_hwnd, modal_active, bmp_count, bmp_deleted, font_count, font_deleted;
static Cell modal_cell;
static W grid[4][4][128], headers[4][128];
static U widths[4], formats[4];
static U report_draws, report_pages, report_fail, report_headings, report_unequal, report_right;
static U (*wnd)(U,U,U,U) MS;
typedef struct {U passwordchar,alive,id,parent,owner,check,enable,visible,iconic,menu,progress,tabs,node,button_count; W text[4096], items[8][128]; unsigned nitems, start, end; int selected; W date[8]; unsigned buttons[8]; int rect[4];} Mock;
static Mock m[4097];
extern void mock_scoped_callback(void);
extern void mock_detach_frame(void *owner);
static U fix03_mode, fix03_step, fix03_form, fix03_button, fix03_reveal, fix03_password, fix03_other;
static U fix03_owner, fix03_owner2;
static U browse_event_mode, browse_event_step, browse_event_form, browse_event_control, browse_event_hits;
static U browse_timer_hits, timer_sets;
static U dbl_mode, dbl_step, dbl_form, dbl_view, dbl_grid, dbl_hits, dbl_grid_hits, dbl_change_hits;
static Cell dbl_child;
static U dbl_owner;
typedef struct { U hwndFrom,idFrom; int code,pad,item,subitem; unsigned newstate,oldstate,changed; int x,y,pad2; U param; unsigned flags; } DblNote;
static void dbl_notify(U control,int x,int y){
 // Wrong iItem/iSubItem intentionally: verify true hit-test coordinates.
 DblNote note={.hwndFrom=control,.idFrom=control,.code=-3,.item=-1,.subitem=0,.x=x,.y=y};
 wnd(dbl_form,78,0,(U)&note);
}
static Cell browse_timer, browse_enabled;
typedef struct { U hwndFrom, idFrom; int code, pad, item, subitem; unsigned newstate, oldstate, changed; } BrowseNote;
static void browse_notify(U item, unsigned newstate, unsigned oldstate, unsigned changed) {
 BrowseNote note={browse_event_control,browse_event_control,-101,0,(int)item,0,newstate,oldstate,changed};
 wnd(browse_event_form,78,0,(U)&note);
}
static U foreground_hwnd, active_hwnd, modal_stack_mode, modal_stack_step, modal_stack_getmsgs;
static U stack_root, stack_mid, stack_leaf, stack_root_button, stack_mid_button;
static U stack_mid_return, stack_leaf_return;
static size_t wlen(const W *s){size_t n=0;while(s[n])n++;return n;}
static void wcopy(W *dst,const W *src){memcpy(dst,src,(wlen(src)+1)*2);}
static U MS fake_common(void *p){assert(*(unsigned*)p==8);return 1;}
static U MS fake_module(U unused){(void)unused;return 1;}
static U MS fake_cursor(U a,U b){(void)a;(void)b;return 1;}
static U fail_register,fail_create,last_style,last_message_flags;
static U label_bkmode,label_textcolor,label_brush_calls;
static U paint_mode,paint_fill,paint_pen,paint_text,paint_round,paint_saved,paint_restored,paint_focus,paint_draws,paint_style;
static U MS fake_paint_save(U dc){assert(dc==123);paint_saved++;return 1;}
static U MS fake_paint_restore(U dc,U saved){assert(dc==123&&saved==1);paint_restored++;return 1;}
static U MS fake_paint_stock(U id){assert(id==18||id==19);return id+100;}
static U MS fake_paint_select(U dc,U obj){assert(dc==123&&obj);return 1;}
static U MS fake_paint_brush(U dc,U color){assert(dc==123);paint_fill=color;return 1;}
static U MS fake_paint_pen(U dc,U color){assert(dc==123);paint_pen=color;return 1;}
static U MS fake_paint_round(U dc,int x,int y,int r,int b,int w,int h){assert(dc==123&&x==0&&y==0&&r==100&&b==32&&w==h);paint_round=w;return 1;}
static U MS fake_paint_focus(U dc,const int *rect){assert(dc==123&&rect[0]==4&&rect[1]==4&&rect[2]==96&&rect[3]==28);paint_focus++;return 1;}

static int workarea[4]={-840,40,0,640};
static U MS fake_monitor(U h,U flags){assert(h&&flags==2);return 77;}
static U MS fake_monitorinfo(U mon,int *info){
 assert(mon==77&&info[0]==40);
 memcpy(info+1,workarea,16);memcpy(info+5,workarea,16);info[9]=0;return 1;
}
static U MS fake_getforeground(void){return 1;}
static U MS fake_sysbrush(U color){assert(color==5);label_brush_calls++;return 555;}
static U MS fake_syscolor(U color){assert(color==8);return 0x123456;}
static U MS fake_bkmode(U dc,U mode){assert(dc==123&&mode==1);label_bkmode=mode;return 2;}
static U MS fake_textcolor(U dc,U color){assert(dc==123);if(paint_mode){paint_text=color;return 0;}assert(color==0x123456);label_textcolor=color;return 0;}

static U MS fake_register(void *p){assert(*(unsigned*)p==80);assert(!((U)*(void**)((char*)p+64)&1));if(fail_register)return 0;memcpy(&wnd,(char*)p+8,8);return 1;}
static U MS fake_create(U ex,const W *cl,const W *text,U style,U x,U y,U w,U h,U parent,U id,U inst,U extra){
    (void)ex;assert(!((U)cl&1));if(fail_create)return 0;last_style=style;(void)x;(void)y;(void)inst;(void)extra;
    assert(w && h && count<4096);Mock *p=&m[++count]; p->alive=1;p->passwordchar=(style&32)?42:0;p->id=id;p->parent=parent;p->rect[0]=(int)x==(int)0x80000000?0:(int)x;p->rect[1]=(int)y==(int)0x80000000?0:(int)y;p->rect[2]=p->rect[0]+(int)w;p->rect[3]=p->rect[1]+(int)h;p->enable=1;p->visible=(style&0x10000000)!=0;p->selected=-1;wcopy(p->text,text);return count;
}
static U MS fake_def(U a,U b,U c,U d){(void)a;(void)b;(void)c;(void)d;return 0;}
static U MS fake_destroy(U h){
 assert(m[h].alive);
 if(modal_stack_mode&&m[h].owner)assert(m[m[h].owner].enable);
 for(U k=1;k<=count;k++)if(m[k].parent==h)m[k].alive=0;
 m[h].alive=0;wnd(h,130,0,0);return 1;
}
static U MS fake_setowner(U h,int index,U owner){
 assert(index==-8&&m[h].alive&&m[owner].alive);
 U old=m[h].owner;m[h].owner=owner;return old;
}
static U MS fake_activewindow(U h){assert(m[h].alive&&m[h].enable);active_hwnd=h;return h;}
static U MS fake_iconic(U h){return m[h].iconic;}
static U MS fake_show(U h,U mode){
 assert(m[h].alive);shown=mode;m[h].visible=mode!=0;if(mode==9)m[h].iconic=0;
 if(mode==3){
  memcpy(m[h].rect,workarea,16);
  U width=workarea[2]-workarea[0],height=workarea[3]-workarea[1];
  wnd(h,5,2,(height<<16)|width);
 }
 return 1;
}
static U MS fake_iswindow(U h){return m[h].alive;}
static U MS fake_invalidate(U h,U r,U erase){(void)r;(void)erase;return m[h].alive;}
static U MS fake_update(U h){return m[h].alive;}
static U MS fake_getmsg(void *p,U h,U a,U b){
 (void)p;(void)h;(void)a;(void)b;
 if(modal_stack_mode){modal_stack_getmsgs++;if(modal_stack_mode==2&&modal_stack_step==2)return 0;}
 return 1;
}
static U MS fake_translate(void *p){(void)p;return 1;}
static U MS fake_dispatch(void *p){
 (void)p;
 if(dbl_mode){
  switch(dbl_step++){
   case 0:dbl_notify(dbl_view,125,25);
          browse_notify(1,2,0,8);break; // Selection generated by same native message cannot replace dblclick.
   case 1:assert(dbl_hits==1);wnd(dbl_child.val,16,0,0);break;
   case 2:assert(dbl_hits==1&&dbl_change_hits==0);dbl_notify(dbl_view,15,10);break; // header
   case 3:assert(dbl_hits==1);dbl_notify(dbl_grid,25,45);break;
   case 4:assert(dbl_grid_hits==1);dbl_notify(dbl_grid,225,25);break; // empty space
   case 5:assert(dbl_grid_hits==1);mock_detach_frame(&dbl_owner);dbl_notify(dbl_grid,25,45);break;
   case 6:assert(dbl_grid_hits==1);browse_notify(0,2,0,8);break;
   case 7:assert(dbl_change_hits==1);wnd(dbl_form,16,0,0);break;
   default:assert(!"unexpected B14D6 message");
  }
  return 1;
 }
 if(browse_event_mode){
  switch(browse_event_step++){
   case 0:browse_notify(0,2,0,8);break;
   case 1:assert(browse_event_hits==1);browse_notify(0,3,2,8);break;
   case 2:assert(browse_event_hits==1);browse_notify(0,0,2,8);break;
   case 3:assert(browse_event_hits==1);browse_notify(1,2,0,1);break;
   case 4:assert(browse_event_hits==1);browse_notify(1,2,0,8);break;
   case 5:assert(browse_event_hits==2&&browse_timer_hits==0&&timer_sets==3);
          wnd(browse_event_form,275,browse_timer.val,0);break;
   case 6:assert(browse_timer_hits==1); // A late WM_TIMER must not run again.
          wnd(browse_event_form,275,browse_timer.val,0);break;
   case 7:assert(browse_timer_hits==1);wnd(browse_event_form,16,0,0);break;
   default:assert(!"unexpected Browse notification");
  }
  return 1;
 }
 if(fix03_mode){
  switch(fix03_step++){
   case 0:wnd(fix03_form,273,m[fix03_button].id,fix03_button);break;
   case 1:assert(fix03_owner==1);wnd(fix03_form,273,m[fix03_button].id,fix03_button);break;
   case 2:assert(fix03_owner==2);mock_detach_frame(&fix03_owner);
          wnd(fix03_form,273,m[fix03_button].id,fix03_button);break;
   case 3:assert(fix03_owner==2);wnd(fix03_form,273,m[fix03_other].id,fix03_other);break;
   case 4:assert(fix03_owner2==1);wnd(fix03_form,273,m[fix03_reveal].id,fix03_reveal);break;
   case 5:assert(m[fix03_password].passwordchar==0);
          assert(m[fix03_reveal].text[0]=='O');wnd(fix03_form,273,m[fix03_reveal].id,fix03_reveal);break;
   case 6:assert(m[fix03_password].passwordchar==42);
          assert(m[fix03_reveal].text[0]=='M');wnd(fix03_form,16,0,0);break;
   default:assert(!"unexpected fix03 event");
  }
  return 1;
 }
 if(modal_stack_mode){
  switch(modal_stack_step++){
   case 0:wnd(stack_root,273,m[stack_root_button].id,stack_root_button);break;
   case 1:assert(!m[stack_root].enable&&m[stack_mid].owner==stack_root);
     wnd(stack_mid,273,m[stack_mid_button].id,stack_mid_button);break;
   case 2:assert(!m[stack_mid].enable&&m[stack_leaf].owner==stack_mid);
     // A disabled parent must ignore a taskbar/title close request.
     wnd(stack_mid,16,0,0);assert(m[stack_mid].alive);
     m[stack_mid].visible=0;
     wnd(stack_leaf,16,0,0);break;
   case 3:assert(stack_leaf_return&&m[stack_mid].enable&&m[stack_mid].visible);
     m[stack_root].iconic=1;
     wnd(stack_mid,16,0,0);break;
   case 4:assert(stack_mid_return&&m[stack_root].enable&&m[stack_root].visible&&!m[stack_root].iconic);
     wnd(stack_root,16,0,0);break;
   default:assert(!"unexpected message after modal stack closure");
  }
  return 1;
 }
 if(modal_active){Cell args[]={modal_cell,NUM(7)};Cell r=invoke_gui(hbc_fn_hrgui_endmodal,2,args);assert(r.tag==1);return 1;}
 switch(idx++){
 case 0:wnd(m[target].parent,273,m[target].id,target);break;
 case 1:wnd(m[target].parent,273,((U)768<<16)|m[change_target].id,change_target);break;
 case 2:wnd(m[target].parent,275,timer_id,0);break;
 case 3:wnd(m[target].parent,273,menu_cmd,0);break;
 case 4:wnd(m[target].parent,273,toolbar_cmd,0);break;
 case 5:wnd(m[panel_target].parent,273,m[panel_target].id,panel_target);break;
 default:fake_destroy(m[target].parent);break;
 }return 1;
}
static U MS fake_settext(U h,const W *t){wcopy(m[h].text,t);return 1;}
static U MS fake_gettext(U h,W *t,U n){assert(wlen(m[h].text)<n);wcopy(t,m[h].text);return wlen(t);}
static U MS fake_enable(U h,U on){m[h].enable=on;return 1;}
static U MS fake_enabled(U h){return m[h].enable;}
static U MS fake_visible(U h){return m[h].visible;}
static U MS fake_setpos(U h,U a,U x,U y,U w,U hh,U flags){
 (void)a;
 int oldw=m[h].rect[2]-m[h].rect[0],oldh=m[h].rect[3]-m[h].rect[1];
 if(!(flags&2)){m[h].rect[0]=x;m[h].rect[1]=y;}
 m[h].rect[2]=m[h].rect[0]+((flags&1)?oldw:(int)w);
 m[h].rect[3]=m[h].rect[1]+((flags&1)?oldh:(int)hh);
 return m[h].alive;
}
static void screenorigin(U h,int *x,int *y){
 *x=*y=0;
 while(h){*x+=m[h].rect[0];*y+=m[h].rect[1];h=m[h].parent;}
}
static U MS fake_getrect(U h,int *r){
 int x,y;screenorigin(m[h].parent,&x,&y);
 memcpy(r,m[h].rect,16);r[0]+=x;r[2]+=x;r[1]+=y;r[3]+=y;return m[h].alive;
}
static U MS fake_map(U a,U b,int *r,U count_){
 int ax,ay,bx,by;screenorigin(a,&ax,&ay);screenorigin(b,&bx,&by);
 for(U i=0;i<count_;i++){r[2*i]+=ax-bx;r[2*i+1]+=ay-by;}
 return 1;
}
static U MS fake_focus(U h){return h;}
static U menu_next=800;
static U MS fake_createmenu(void){return ++menu_next;}
static U MS fake_getmenu(U h){return m[h].menu;}
static U MS fake_setmenu(U h,U menu){m[h].menu=menu;return 1;}
static U MS fake_appendmenu(U h,U flags,U id,const W *text_){(void)h;(void)text_;if(!flags)menu_cmd=id;return 1;}
static U MS fake_redraw(U h){return !!h;}
static U MS fake_destroymenu(U h){popup_destroyed++;return !!h;}
static U dialog_cancel;
static U MS fake_file_dialog(void *p){
 assert(*(unsigned*)p==152);
 if(dialog_cancel)return 0;
 W *path=*(W**)((char*)p+48);
 const W value[]={'C',':','/','x','.','t','x','t',0};
 wcopy(path,value);return 1;
}
static U MS fake_dlg_error(void){return 0;}
static U MS fake_color(void *p){assert(*(unsigned*)p==72);*(unsigned*)((char*)p+24)=0x123456;return 1;}
static U MS fake_font(void *p){
 assert(*(unsigned*)p==104);W *lf=*(W**)((char*)p+24);
 if(dialog_cancel)return 0;
 *(unsigned*)((char*)p+32)=140;*(unsigned*)((char*)p+40)=0x123456;
 *(unsigned*)((char*)lf+16)=700;*((unsigned char*)lf+20)=1;
 const W face[]={'T','e','s','t',0};wcopy((W*)((char*)lf+28),face);return 1;
}
static U MS fake_printdlg(void *p){
 assert(*(unsigned*)p==120);
 *(U*)((char*)p+16)=1001;*(U*)((char*)p+24)=1002;
 if(print_mode==1)return 0;
 *(U*)((char*)p+32)=1003;return 1;
}
static U MS fake_globalfree(U h){assert(h==1001||h==1002);print_frees++;return 0;}
static U MS fake_startdoc(U h,void *p){assert(h==1003&&*(unsigned*)p==40);print_calls++;return 1;}
static U MS fake_startpage(U h){assert(h==1003);print_calls++;report_pages++;return 1;}
static U MS fake_textout(U h,U x,U y,const W *t,U len){assert(h==1003&&x==100&&y==100&&len==wlen(t));print_calls++;return print_mode!=2;}
static U MS fake_endpage(U h){assert(h==1003);print_calls++;return 1;}
static U MS fake_enddoc(U h){assert(h==1003);print_calls++;return 1;}
static U MS fake_abortdoc(U h){assert(h==1003);print_aborts++;return 1;}
static U MS fake_deletedc(U h){assert(h==1003);print_dc_deleted++;return 1;}
static U MS fake_caps(U h,U cap){assert(h==1003);switch(cap){case 8:return 1200;case 10:return 1600;case 88:case 90:return 100;default:assert(0);return 0;}}
static U MS fake_metrics(U h,void *p){assert(h==1003);memset(p,0,60);*(unsigned*)p=20;*((unsigned*)p+4)=2;return 1;}
static U MS fake_draw(U h,const W*t,int n,const int*r,U flags){
 if(paint_mode&&h==123){assert(n>0&&*t&&r[0]==0&&r[1]==0&&r[2]==100&&r[3]==32&&flags==37);paint_draws++;return 20;}
 assert(h==1003&&(flags&~3)==34852&&r[0]>=50&&r[2]<=1150&&r[2]>r[0]&&r[1]>=50&&r[3]-r[1]==26&&r[3]<=1550);
 assert(n==-1||n>0);assert(*t);report_draws++;
 if(t[0]=='H'&&t[1]=='e'&&t[2]=='a'&&t[3]=='d')report_headings++;
 if(report_unequal && r[0]==50 && t[0]=='H')assert(r[2]==322);
 if((flags&3)==2)report_right++;
 return report_fail?0:26;
}
// Native COM layout fake: real Win64 callback ABI and asynchronous completion.
typedef struct {void **vt; U refs;} WebObj;
static void *env_vt[4],*ctrl_vt[26],*web_vt[44];
static WebObj env_obj={env_vt,1},ctrl_obj={ctrl_vt,1},web_obj={web_vt,1};
static void *pending_env,*pending_ctrl,*pending_script;
static U missing_loader,web_init_calls,web_close_calls,web_bounds_calls,web_value_calls,web_nav_kind,web_back_calls,web_forward_calls,web_reload_calls,web_stop_calls;
static U web_hwnd,web_eval_calls;
static W web_last[4096];
static U MS web_add(void *o){return ++((WebObj*)o)->refs;}
static U MS web_rel(void *o){assert(((WebObj*)o)->refs);return --((WebObj*)o)->refs;}
static void cb_hold(void *o){((U(MS*)(void*))(*(void***)o)[1])(o);}
static void cb_drop(void *o){((U(MS*)(void*))(*(void***)o)[2])(o);}
static void cb_done(void **pending,U hr,void *result){void *o=*pending;assert(o);*pending=NULL;((U(MS*)(void*,U,void*))(*(void***)o)[3])(o,hr,result);cb_drop(o);}
static U MS web_env_create(void *o,U hwnd,void *cb){assert(o==&env_obj&&m[hwnd].alive);web_hwnd=hwnd;pending_ctrl=cb;cb_hold(cb);return 0;}
static U MS web_getcore(void *o,void **p){assert(o==&ctrl_obj);*p=&web_obj;web_add(*p);return 0;}
static U MS web_bounds(void *o,const int *r){assert(o==&ctrl_obj&&r[0]==0&&r[1]==0&&r[2]>0&&r[3]>0);web_bounds_calls++;return 0;}
static U MS web_visible(void *o,U on){assert(o==&ctrl_obj&&on==1);return 0;}
static U MS web_close(void *o){assert(o==&ctrl_obj);web_close_calls++;return 0;}
static U MS web_nav(void *o,const W *url){assert(o==&web_obj&&wlen(url)<4096);wcopy(web_last,url);web_nav_kind=1;web_value_calls++;return 0;}
static U MS web_html(void *o,const W *html){assert(o==&web_obj&&wlen(html)<4096);wcopy(web_last,html);web_nav_kind=2;web_value_calls++;return 0;}
static U MS web_back(void *o){assert(o==&web_obj);web_back_calls++;return 0;}
static U MS web_forward(void *o){assert(o==&web_obj);web_forward_calls++;return 0;}
static U MS web_reload(void *o){assert(o==&web_obj);web_reload_calls++;return 0;}
static U MS web_stop(void *o){assert(o==&web_obj);web_stop_calls++;return 0;}
static U MS web_canback(void *o,int *p){assert(o==&web_obj);*p=1;return 0;}
static U MS web_canforward(void *o,int *p){assert(o==&web_obj);*p=0;return 0;}
static U MS web_url(void *o,W **p){assert(o==&web_obj);const W url[]={'a','b','o','u','t',':','b','l','a','n','k',0};*p=malloc(sizeof(url));memcpy(*p,url,sizeof(url));return 0;}
static U MS web_eval(void *o,const W* js,void *cb){assert(o==&web_obj&&js[0]=='1'&&cb);web_eval_calls++;pending_script=cb;cb_hold(cb);return 0;}
static int odbc_error, odbc_missing, odbc_allocated, odbc_freed, odbc_index;
static int odbc_empty, odbc_overflow, odbc_long;
static U MS fake_webload(const W *name,U file,U flags){
 if(name[0]=='o'){assert(!file&&flags==2048);return odbc_missing?0:2;}
 assert(name[0]=='W'&&!file&&flags==2560);return missing_loader?0:1;
}
static int16_t MS fake_odbc_alloc(int16_t type,void *input,void **out){
 assert(type==1&&!input);*out=(void*)7;odbc_allocated++;return 0;
}
static int16_t MS fake_odbc_attr(void *env,int attr,void *value,int len){
 assert(env==(void*)7&&attr==200&&value==(void*)3&&len==0);return odbc_error==1?-1:0;
}
static int16_t MS fake_odbc_free(int16_t type,void *env){
 assert(type==1&&env==(void*)7);odbc_freed++;return 0;
}
static int16_t mock_odbc_list(int dsn, void *env,uint16_t direction,W *name,int16_t cap,int16_t *len,W *attr,int16_t acap,int16_t *alen){
 assert(env==(void*)7&&cap==512&&acap==4096);
 if(direction==2)odbc_index=0;else assert(direction==1);
 if(odbc_error==2&&odbc_index==1)return -1;
 if(odbc_empty||odbc_index>=(odbc_overflow?257:2))return 100;
 const char *v=dsn?(odbc_index?"Remote DSN":"Local DSN"):(odbc_index?"MariaDB ODBC Driver":"MySQL ODBC Unicode Driver");
 size_t n=strlen(v);for(size_t i=0;i<n;i++)name[i]=(W)v[i];name[n]=0;
 *len=odbc_long?512:(int16_t)n;attr[0]=0;*alen=0;odbc_index++;
 return odbc_index==1?1:0;
}
static int16_t MS fake_odbc_drivers(void *env,uint16_t direction,W *name,int16_t cap,int16_t *len,W *attr,int16_t acap,int16_t *alen){
 return mock_odbc_list(0,env,direction,name,cap,len,attr,acap,alen);
}
static int16_t MS fake_odbc_sources(void *env,uint16_t direction,W *name,int16_t cap,int16_t *len,W *attr,int16_t acap,int16_t *alen){
 return mock_odbc_list(1,env,direction,name,cap,len,attr,acap,alen);
}
static U MS fake_coinit(U reserved,U flags){assert(!reserved&&flags==2);web_init_calls++;return 0;}
static U MS fake_memfree(void *p){free(p);return 0;}
static U MS fake_clientrect(U h,int *out){assert(m[h].alive);out[0]=out[1]=0;out[2]=m[h].rect[2]-m[h].rect[0];out[3]=m[h].rect[3]-m[h].rect[1];return 1;}
static U MS fake_webenvironment(U path,U data,U options,void *cb){
 assert(!path&&!data&&!options&&cb&&!pending_env);
 env_vt[3]=web_env_create;ctrl_vt[1]=web_add;ctrl_vt[2]=web_rel;ctrl_vt[4]=web_visible;ctrl_vt[6]=web_bounds;ctrl_vt[24]=web_close;ctrl_vt[25]=web_getcore;
 web_vt[2]=web_rel;web_vt[4]=web_url;web_vt[5]=web_nav;web_vt[6]=web_html;web_vt[29]=web_eval;web_vt[31]=web_reload;web_vt[38]=web_canback;web_vt[39]=web_canforward;web_vt[40]=web_back;web_vt[41]=web_forward;web_vt[43]=web_stop;
 // IUnknown exactly, then unknown IID.
 U iid[2]={0,0x46000000000000c0ULL};void *q=NULL;
 U(MS*qi)(void*,void*,void**)=(*(void***)cb)[0];assert(qi(cb,iid,&q)==0&&q==cb);cb_drop(q);iid[0]=123;q=cb;assert((uint32_t)qi(cb,iid,&q)==0x80004002&&!q);
 pending_env=cb;cb_hold(cb);return 0;
}
static U MS fake_getcursor(int *p){p[0]=12;p[1]=34;return 1;}
static U MS fake_foreground(U h){assert(m[h].alive);foreground_hwnd=h;return 1;}
static U MS fake_trackpopup(U h,U flags,U x,U y,U zero,U owner,U rect){assert(h&&flags==386&&x==12&&y==34&&!zero&&m[owner].alive&&!rect);return popup_cancel?0:menu_cmd;}
static U MS fake_loadimage(U i,const W *f,U t,U w,U h,U flags){(void)i;(void)f;(void)t;(void)w;(void)h;(void)flags;return 900+(++bmp_count);}
static U MS fake_deleteobject(U h){assert(h>900);if(h>=2000)font_deleted++;else bmp_deleted++;return 1;}
static U MS fake_createfont(void *p){unsigned weight=*(unsigned*)((char*)p+16);assert(weight==400||weight==700);return 2000+(++font_count);}
static U MS fake_settimer(U h,U id,U interval,U cb){assert(h&&interval>=10&&!cb);timer_id=id;timer_sets++;return id;}
static U MS fake_killtimer(U h,U id){assert(h&&id);return 1;}
static U MS fake_send(U h,U msg,U w,U l){switch(msg){
 case 11: assert(m[h].alive&&l==0&&w<=1);if(w)redraw_on++;else redraw_off++;return 0;
 case 48:assert((w==0||w>=2000)&&l==1);return 0;
 case 49:return 0;
 case 204:m[h].passwordchar=w;return 0;
 case 210:return m[h].passwordchar;
 case 4193: assert(w==columns); assert(*(unsigned*)l==7);assert(w<4);wcopy(headers[w],*(const W**)(l+16));widths[w]=*(unsigned*)(l+8);formats[w]=*(unsigned*)(l+4);return columns++;
 case 4192:assert(w<columns&&*(unsigned*)l==4);wcopy(headers[w],*(const W**)(l+16));return 1;
 case 4191:assert(w<columns&&*(unsigned*)(l+24)==4096);wcopy(*(W**)(l+16),headers[w]);*(unsigned*)(l+4)=formats[w];return 1;
 case 4139:assert(*(unsigned*)(l+16)==3);m[h].selected=(*(unsigned*)(l+12)&2)?(int)w:-1;return 1;
 case 4115:assert(w<rows);return 1;
 case 4117:assert(w==0 && l<rows);return 1;
 case 4108:return m[h].selected;
 case 4132:case 4134:assert(l<=16777215);return 1;
 case 4153:{
   int *hit=(int *)l; int x=hit[0],y=hit[1]; (void)w;
   if(x<0||y<20||((unsigned)x/100)>=columns||((unsigned)(y-20)/20)>=rows){hit[2]=1;hit[3]=hit[4]=-1;return (U)-1;}
   hit[2]=4;hit[3]=(y-20)/20;hit[4]=x/100;return hit[3];
 }
 case 4143: assert(w<=100000000&&l==0);rows=w;return 1;
 case 4100: return rows;
 case 4173: assert(*(unsigned*)(l+4)==rows);return rows++;
 case 4212: {unsigned col=*(unsigned*)(l+8);assert(w<rows && col<columns && w<4 && col<4);const W* t=*(const W**)(l+24);assert(wlen(t)<128);wcopy(grid[w][col],t);return 1;}
 case 4211: {unsigned col=*(unsigned*)(l+8);assert(w<rows && col<columns);W* t=*(W**)(l+24);wcopy(t,grid[w][col]);return wlen(t);}
case 177:m[h].start=w;m[h].end=l;return 0;
 case 183:return 0;
 case 194:{W *dst=m[h].text;const W *src=(const W*)l;size_t len=wlen(src),old=wlen(dst);
 assert(m[h].start<=m[h].end&&m[h].end<=old&&old+len<4096);
 memmove(dst+m[h].start+len,dst+m[h].end,(old-m[h].end+1)*2);
 memcpy(dst+m[h].start,src,len*2);return 0;}
 case 197:return 0;
 case 244:if(paint_mode)paint_style=w;return 0;
 case 4150:case 4127:return 0;
 case 241:m[h].check=w;return 0;case 240:return m[h].check;case 334:case 390:m[h].selected=w;return w;case 327:case 392:return m[h].selected;
 case 323:case 384:assert(m[h].nitems<8);wcopy(m[h].items[m[h].nitems],(const W*)l);return m[h].nitems++;
 case 326:case 395:return m[h].nitems;
 case 329:case 394:assert(w<m[h].nitems);return wlen(m[h].items[w]);
 case 328:case 393:assert(w<m[h].nitems);wcopy((W*)l,m[h].items[w]);return wlen(m[h].items[w]);
 case 324:case 386:assert(w<m[h].nitems);return --m[h].nitems;
 case 331:case 388:m[h].nitems=0;return 0;
 case 1026:m[h].progress=w;return 0;case 1032:return m[h].progress;
 case 4402:m[h].node+=1;return 100+m[h].node;
 case 4363:m[h].selected=l;return 1;
 case 4362:return m[h].selected;
 case 4353:m[h].node=0;return 1;
 case 4354:return 1;
 case 4868:return m[h].tabs;
 case 4926:if(!m[h].tabs)m[h].selected=0;return m[h].tabs++;
 case 4876:m[h].selected=w;return w;
 case 4875:return m[h].selected;
 case 4873:m[h].tabs=0;m[h].selected=-1;return 1;
 case 4098:memcpy(m[h].date,(void*)l,16);return 1;
 case 4097:if(l<=16777215)return 1;memcpy((void*)l,m[h].date,16);return 0; // picker
 case 1035:case 1028:return 1;case 370:return 0;
 case 1054:case 1057:return 1;
 case 1048:return m[h].button_count;
 case 1101:return 0;
 case 1092:assert(m[h].button_count<8);m[h].buttons[m[h].button_count++]=*(unsigned*)(l+4);if(*(unsigned*)(l+4))toolbar_cmd=*(unsigned*)(l+4);return 1;
 case 1047:assert(w<m[h].button_count);*(unsigned*)(l+4)=m[h].buttons[w];return 1;
 case 4104:assert(w<rows);rows--;return 1;
 case 4105:rows=0;return 1;
 case 4125:assert(w<columns);return widths[w];
 case 4126:assert(w<columns);widths[w]=l;return 1;
 default:fprintf(stderr,"unknown SendMessage %llu\n",(unsigned long long)msg);assert(0);return 0;}}
static U MS fake_message(U h,const W*t,const W*title,U flags){(void)h;(void)t;(void)title;last_message_flags=flags;return flags==36?6:1;}
static U MS fake_id(U h){return m[h].id;}
// V0026 added direct Kernel32 imports for the remember-user adapter.
 // Keep this regression hermetic: a single synthetic file, entirely in memory.
static unsigned char remember_file[4114];
static unsigned remember_size, remember_exists, remember_open, remember_write, remember_last_error=1234;
static void remember_path(const W *path){
 const char *expected="remember-test.json";
 for(unsigned i=0;i<=strlen(expected);++i)assert(path[i]==(W)expected[i]);
}
U MS CreateFileW(const W *path,U access,U sharing,U security,U disposition,U flags,U template_){
 remember_path(path);assert(!remember_open&&security==0&&flags==128&&template_==0);
 if(access==0x80000000){assert(sharing==1&&disposition==3);if(!remember_exists){remember_last_error=2;return (U)-1;}remember_write=0;}
 else {assert(access==0x40000000&&sharing==0&&disposition==2);remember_exists=1;remember_size=0;remember_write=1;}
 remember_open=1;return 42;
}
U MS ReadFile(U h,void *out,unsigned n,unsigned *got,U overlapped){
 assert(h==42&&remember_open&&!remember_write&&!overlapped);
 *got=remember_size<n?remember_size:n;memcpy(out,remember_file,*got);return 1;
}
U MS WriteFile(U h,const void *in,unsigned n,unsigned *put,U overlapped){
 assert(h==42&&remember_open&&remember_write&&!overlapped&&n<=sizeof(remember_file));
 memcpy(remember_file,in,n);remember_size=n;*put=n;return 1;
}
U MS CloseHandle(U h){assert(h==42&&remember_open);remember_open=0;return 1;}
U MS DeleteFileW(const W *path){
 remember_path(path);assert(!remember_open);
 if(!remember_exists){remember_last_error=2;return 0;}remember_exists=0;remember_size=0;return 1;
}
U MS GetLastError(void){return remember_last_error;}
U MS LoadLibraryA(const char *s){assert(s);return 1;}
void * MS GetProcAddress(U m_,const char *s){
 (void)m_;
#define MATCH(name,fn) if(!strcmp(s,name))return (void*)fn
 MATCH("SQLAllocHandle",fake_odbc_alloc);MATCH("SQLSetEnvAttr",fake_odbc_attr);MATCH("SQLFreeHandle",fake_odbc_free);MATCH("SQLDriversW",fake_odbc_drivers);MATCH("SQLDataSourcesW",fake_odbc_sources);
 MATCH("MonitorFromWindow",fake_monitor);MATCH("GetMonitorInfoW",fake_monitorinfo);MATCH("GetForegroundWindow",fake_getforeground);
 MATCH("GetSysColorBrush",fake_sysbrush);MATCH("GetSysColor",fake_syscolor);MATCH("SetBkMode",fake_bkmode);MATCH("SetTextColor",fake_textcolor);
 MATCH("RegisterClassExW",fake_register);MATCH("CreateWindowExW",fake_create);MATCH("DefWindowProcW",fake_def);
 MATCH("DestroyWindow",fake_destroy);MATCH("ShowWindow",fake_show);MATCH("UpdateWindow",fake_update);MATCH("InvalidateRect",fake_invalidate);if(!strcmp(s,"DrawFocusRect"))return paint_mode?(void*)fake_paint_focus:(void*)fake_invalidate;
 MATCH("GetMessageW",fake_getmsg);MATCH("TranslateMessage",fake_translate);MATCH("DispatchMessageW",fake_dispatch);
 MATCH("SetWindowTextW",fake_settext);MATCH("GetWindowTextW",fake_gettext);MATCH("IsWindow",fake_iswindow);
 MATCH("EnableWindow",fake_enable);MATCH("IsWindowEnabled",fake_enabled);MATCH("SendMessageW",fake_send);
 MATCH("MessageBoxW",fake_message);MATCH("LoadCursorW",fake_cursor);MATCH("GetDlgCtrlID",fake_id);
 MATCH("GetModuleHandleW",fake_module);
 MATCH("LoadLibraryExW",fake_webload);MATCH("CreateCoreWebView2EnvironmentWithOptions",fake_webenvironment);MATCH("CoInitializeEx",fake_coinit);MATCH("CoTaskMemFree",fake_memfree);MATCH("GetClientRect",fake_clientrect);
 MATCH("ChooseFontW",fake_font);MATCH("CreateFontIndirectW",fake_createfont);MATCH("PrintDlgW",fake_printdlg);
 MATCH("GlobalFree",fake_globalfree);MATCH("StartDocW",fake_startdoc);MATCH("StartPage",fake_startpage);
 MATCH("GetDeviceCaps",fake_caps);MATCH("GetTextMetricsW",fake_metrics);MATCH("DrawTextW",fake_draw);MATCH("TextOutW",fake_textout);MATCH("EndPage",fake_endpage);MATCH("EndDoc",fake_enddoc);MATCH("AbortDoc",fake_abortdoc);MATCH("DeleteDC",fake_deletedc);
 MATCH("GetCursorPos",fake_getcursor);MATCH("SetForegroundWindow",fake_foreground);MATCH("TrackPopupMenu",fake_trackpopup);
 MATCH("SetWindowLongPtrW",fake_setowner);MATCH("SetActiveWindow",fake_activewindow);MATCH("IsIconic",fake_iconic);
 MATCH("SetWindowPos",fake_setpos);MATCH("GetWindowRect",fake_getrect);MATCH("MapWindowPoints",fake_map);MATCH("IsWindowVisible",fake_visible);MATCH("SetFocus",fake_focus);
 MATCH("CreateMenu",fake_createmenu);MATCH("CreatePopupMenu",fake_createmenu);MATCH("GetMenu",fake_getmenu);
 MATCH("SetMenu",fake_setmenu);MATCH("AppendMenuW",fake_appendmenu);MATCH("DrawMenuBar",fake_redraw);
 MATCH("DestroyMenu",fake_destroymenu);MATCH("LoadImageW",fake_loadimage);MATCH("DeleteObject",fake_deleteobject);MATCH("GetOpenFileNameW",fake_file_dialog);MATCH("GetSaveFileNameW",fake_file_dialog);MATCH("CommDlgExtendedError",fake_dlg_error);MATCH("ChooseColorW",fake_color);MATCH("SetTimer",fake_settimer);MATCH("KillTimer",fake_killtimer);MATCH("InitCommonControlsEx",fake_common);
 if(paint_mode){
  MATCH("SaveDC",fake_paint_save);MATCH("RestoreDC",fake_paint_restore);
  MATCH("GetStockObject",fake_paint_stock);MATCH("SelectObject",fake_paint_select);
  MATCH("SetDCBrushColor",fake_paint_brush);MATCH("SetDCPenColor",fake_paint_pen);
  MATCH("RoundRect",fake_paint_round);MATCH("DrawFocusRect",fake_paint_focus);
 }
 /* Optional native paint/subclass APIs are unavailable in other mock modes. */
 if(!strcmp(s,"SaveDC")||!strcmp(s,"SetWindowSubclass"))return NULL;
 assert(!"unknown API");return NULL;
}
int MS MultiByteToWideChar(U cp,U flags,const char*s,U len,W *out,U cap){
 (void)flags;assert(cp==65001 && len<=cap);for(U i=0;i<len;i++)out[i]=(unsigned char)s[i];return len;
}
int MS WideCharToMultiByte(U cp,U flags,const W*s,U len,char*out,U cap,U a,U b){
 (void)flags;(void)a;(void)b;assert(cp==65001 && len<=cap);for(U i=0;i<len;i++)out[i]=(char)s[i];return len;
}
void *hbc_alloc(U n){void *p=malloc(n);assert(p);return p;}
char *hbc_strcpy(const char*s,U n){U *p=calloc(1,16+n+1);assert(p);p[0]=p[1]=n;memcpy(p+2,s,n);return (char*)(p+2);}
static Cell text(const char*s){return (Cell){4,(U)hbc_strcpy(s,strlen(s))};}
static void drop(Cell c){if(c.tag==4)free((void*)(c.val-16));}
static void equal_at(Cell c,U t,U v,int line){if(c.tag!=t || c.val!=v)fprintf(stderr,"line %d: actual %llu/%llu expected %llu/%llu\n",line,(unsigned long long)c.tag,(unsigned long long)c.val,(unsigned long long)t,(unsigned long long)v);assert(c.tag==t && c.val==v);}
#define equal(c,t,v) equal_at((c),(t),(v),__LINE__)
static void equaltext(Cell c,const char*s){assert(c.tag==4 && !strcmp((char*)c.val,s));drop(c);}
static U __attribute__((aligned(2))) clicked(void){
 clicks++;modal_active=1;
 Cell r=invoke_gui(hbc_fn_hrgui_formshowmodal,1,&modal_cell);
 assert(r.tag==0&&r.val==7&&m[m[target].parent].enable==1&&m[modal_hwnd].alive==0);
 modal_active=0;return 0;
}
static U __attribute__((aligned(2))) panelclicked(void){panel_hits++;Cell r=invoke_gui(hbc_fn_hrgui_activeform,0,NULL);assert(r.tag==0&&r.val==root_id);return 0;}
static U __attribute__((aligned(2))) changed(void){change_hits++;return 0;}
static U __attribute__((aligned(2))) timed(void){timer_hits++;return 0;}
static U __attribute__((aligned(2))) menued(void){menu_hits++;return 0;}
static U __attribute__((aligned(2))) popuped(void){popup_hits++;return 0;}
static U __attribute__((aligned(2))) tooled(void){toolbar_hits++;return 0;}

#define CALL(fn,...) invoke_gui(hbc_fn_hrgui_##fn,sizeof((Cell[]){__VA_ARGS__})/sizeof(Cell),(Cell[]){__VA_ARGS__})
static void check_odbc_array(Cell arr,const char *first,const char *second){
 assert(arr.tag==8);Cell *items=(Cell*)arr.val;assert(((U*)items)[-1]==2);
 equaltext(items[0],first);equaltext(items[1],second);free((void*)(arr.val-8));
}
static void test_odbc(void){
 odbc_missing=1;equal(invoke_gui(hbc_fn_hrgui_odbcdrivercount,0,NULL),0,(U)-1);odbc_missing=0;
 equal(invoke_gui(hbc_fn_hrgui_odbcdrivercount,0,NULL),0,2);
 equaltext(CALL(odbcdrivername,NUM(1)),"MySQL ODBC Unicode Driver");
 equaltext(CALL(odbcdrivername,NUM(2)),"MariaDB ODBC Driver");
 equal(invoke_gui(hbc_fn_hrgui_odbcdatasourcecount,0,NULL),0,2);
 equaltext(CALL(odbcdatasourcename,NUM(2)),"Remote DSN");
 equaltext(CALL(odbcdrivername,NUM(1)),"MySQL ODBC Unicode Driver");
 check_odbc_array(invoke_gui(hbc_fn_hrgui_odbcdrivers,0,NULL),"MySQL ODBC Unicode Driver","MariaDB ODBC Driver");
 check_odbc_array(invoke_gui(hbc_fn_hrgui_odbcdatasources,0,NULL),"Local DSN","Remote DSN");
 equal(CALL(odbcdrivername,NUM(3)),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 odbc_error=1;equal(invoke_gui(hbc_fn_hrgui_odbcdrivercount,0,NULL),0,(U)-1);
 odbc_error=2;equal(invoke_gui(hbc_fn_hrgui_odbcdatasources,0,NULL),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(odbcdatasourcename,NUM(1)),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);odbc_error=0;
 odbc_overflow=1;equal(invoke_gui(hbc_fn_hrgui_odbcdrivercount,0,NULL),0,(U)-1);odbc_overflow=0;
 odbc_long=1;equal(invoke_gui(hbc_fn_hrgui_odbcdrivercount,0,NULL),0,(U)-1);odbc_long=0;
 odbc_empty=1;Cell arr=invoke_gui(hbc_fn_hrgui_odbcdrivers,0,NULL);assert(arr.tag==8&&((U*)arr.val)[-1]==0);free((void*)(arr.val-8));odbc_empty=0;
 assert(odbc_allocated==odbc_freed);
 puts("ODBC discovery mock: OK (drivers, DSN, arrays, refresh, failures, cleanup)");
}
static U __attribute__((aligned(2))) test_leaf_open(void){
 Cell f=NUM(stack_leaf);
 equal(invoke_gui(hbc_fn_hrgui_formshowmodal,1,&f),0,0);
 assert(!m[stack_leaf].alive&&m[stack_mid].enable);
 if(modal_stack_mode==1)assert(m[stack_mid].visible&&active_hwnd==stack_mid&&foreground_hwnd==stack_mid);
 stack_leaf_return=1;return 0;
}
static U __attribute__((aligned(2))) test_mid_open(void){
 Cell f=NUM(stack_mid);
 equal(invoke_gui(hbc_fn_hrgui_formshowmodal,1,&f),0,0);
 assert(!m[stack_mid].alive&&m[stack_root].enable);
 if(modal_stack_mode==1)assert(m[stack_root].visible&&!m[stack_root].iconic&&active_hwnd==stack_root&&foreground_hwnd==stack_root);
 stack_mid_return=1;return 0;
}
static void test_modal_stack(U mode){
 modal_stack_mode=mode;
 Cell title=text("Modal stack"), label=text("Open"), event=text("OnClick");
 Cell root=CALL(formnew,title,NUM(500),NUM(400));stack_root=root.val;
 Cell mid=CALL(formnew,title,NUM(300),NUM(200));stack_mid=mid.val;
 Cell leaf=CALL(formnew,title,NUM(400),NUM(300));stack_leaf=leaf.val;
 Cell b1=CALL(buttonnew,root,label,NUM(10),NUM(10),NUM(80),NUM(25));stack_root_button=b1.val;
 Cell b2=CALL(buttonnew,mid,label,NUM(10),NUM(10),NUM(80),NUM(25));stack_mid_button=b2.val;
 equal(CALL(onevent,b1,event,((Cell){7,(U)test_mid_open})),1,0);
 equal(CALL(onevent,b2,event,((Cell){7,(U)test_leaf_open})),1,0);
 equal(CALL(formrun,root),1,0);
 assert(stack_mid_return&&stack_leaf_return&&!m[stack_root].alive&&!m[stack_mid].alive&&!m[stack_leaf].alive);
 assert(modal_stack_getmsgs==(mode==1?5:3));
 drop(title);drop(label);drop(event);
 puts(mode==1?"GUI modal stack: OK (ownership, previous form, X, no orphan)":"GUI WM_QUIT stack: OK (all loops unwind)");
}
static U __attribute__((aligned(2))) browse_changed(void){
 browse_event_hits++;
 equal(CALL(setprop,browse_timer,browse_enabled,BOOL(1)),1,0);
 return 0;
}
static U __attribute__((aligned(2))) browse_flush(void){
 browse_timer_hits++;
 equal(CALL(setprop,browse_timer,browse_enabled,BOOL(0)),1,0);
 return 0;
}
// Exact x64 NMLVDISPINFOW layout for text request.
typedef struct {U hwndFrom,idFrom;int code,pad;unsigned mask;int item,subitem;unsigned state,stateMask,pad2;W *text;int capacity,pad3;} VirtualNote;
static Cell virtual_view;
static U virtual_hits;
static int virtual_row_expected,virtual_col_expected;
static U __attribute__((aligned(2))) virtual_read(void){
 virtual_hits++;
 equal(CALL(virtualrow,virtual_view),0,(U)virtual_row_expected);
 equal(CALL(virtualcol,virtual_view),0,(U)virtual_col_expected);
 Cell v=text("CELDA");
 equal(CALL(virtualtext,virtual_view,v),3,1);drop(v);
 return 0;
}
static void test_virtual_browse(void){
 Cell title=text("Owner data"),label=text("Key");
 Cell f=CALL(formnew,title,NUM(400),NUM(300));
 virtual_view=CALL(virtualbrowsenew,f,NUM(1),NUM(1),NUM(120),NUM(100));
 assert(virtual_view.tag==0&&(last_style&0x1000)&&(last_style&4));
 equal(CALL(virtualmode,virtual_view),3,1);
 equal(CALL(browseaddcol,virtual_view,label,label,NUM(100),NUM(0)),0,0);
 equal(CALL(virtualcount,virtual_view,NUM(1000000)),1,0); // provider required
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(virtualprovider,virtual_view,((Cell){7,(U)virtual_read})),3,1);
 equal(CALL(virtualcount,virtual_view,NUM(1000000)),3,1);
 equal(CALL(browserowcount,virtual_view),0,1000000);
 assert(!virtual_hits);
 virtual_row_expected=999999;virtual_col_expected=0;
 W out[8]={99,99,99,99,99,99,99,99};
 VirtualNote note={virtual_view.val,virtual_view.val,-177,0,1,999999,0,0,0,0,out,4,0};
 wnd(f.val,78,0,(U)&note);
 assert(out[0]=='C'&&out[1]=='E'&&out[2]=='L'&&out[3]==0&&out[4]==99&&virtual_hits==1);
 equaltext(CALL(browsegetcell,virtual_view,NUM(999999),NUM(0)),"CELDA");
 assert(virtual_hits==2);
 note.item=1000000;out[0]=99;wnd(f.val,78,0,(U)&note);
 assert(out[0]==0&&virtual_hits==2);
 equal(CALL(browsesetcell,virtual_view,NUM(0),NUM(0),label),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 // A scoped descriptor referring to an ended PRG frame must never run.
 U owner=0, descriptor[2]={(U)mock_scoped_callback,(U)&owner};
 equal(CALL(virtualprovider,virtual_view,((Cell){7,((U)descriptor)|1})),3,1);
 mock_detach_frame(&owner);
 note.item=0;out[0]=99;wnd(f.val,78,0,(U)&note);
 assert(!owner&&out[0]==0);
 equal(CALL(virtualcount,virtual_view,NUM(0)),3,1);
 equal(CALL(browserowcount,virtual_view),0,0);
 equal(CALL(formclose,f),1,0);
 drop(title);drop(label);
 puts("PASS B14D8 owner-data Win64 ABI mock (1M count, on-demand callback, bounds, text truncation, scoped detach)");
}
static void test_browse_event(void){
 Cell title=text("Browse selection"), event=text("OnChange"), onTimer=text("OnTimer");
 Cell f=CALL(formnew,title,NUM(400),NUM(260));
 Cell b=CALL(browsenew,f,NUM(12),NUM(12),NUM(340),NUM(200));
 assert(f.tag==0&&b.tag==0);
 browse_event_form=f.val;browse_event_control=b.val;
 browse_enabled=text("lEnabled");
 browse_timer=CALL(timernew,f,NUM(600));assert(browse_timer.tag==0);
 equal(CALL(onevent,browse_timer,onTimer,((Cell){7,(U)browse_flush})),1,0);
 equal(CALL(setprop,browse_timer,browse_enabled,BOOL(0)),1,0);
 equal(CALL(onevent,b,event,((Cell){7,(U)browse_changed})),1,0);
 browse_event_mode=1;
 // Selection before activation is ignored.
 browse_notify(0,2,0,8);
 equal(CALL(formshowmodal,f),0,0);
 assert(browse_event_hits==2&&browse_timer_hits==1&&!m[f.val].alive);
 drop(title);drop(event);drop(onTimer);drop(browse_enabled);
 puts("GUI Browse selection event: OK (gain only, timer rearm, one flush, late timer ignored, modal close)");
}
static U dbl_desc[2];
static U __attribute__((aligned(2))) dbl_changed(void){
 dbl_change_hits++;
 equal(CALL(browsedblrow,NUM(dbl_view)),0,(U)-1);
 return 0;
}
static U __attribute__((aligned(2))) dbl_callback(void){
 dbl_hits++;
 equal(CALL(browsedblrow,NUM(dbl_view)),0,0);
 equal(CALL(browsedblcol,NUM(dbl_view)),0,1);
 equal(CALL(browsedblrow,NUM(dbl_grid)),0,(U)-1);
 // Real nested modal run independent from the native notification lifetime.
 equal(CALL(formshowmodal,dbl_child),0,0);
 equal(CALL(browsedblcol,NUM(dbl_view)),0,1);
 return 0;
}
static U __attribute__((aligned(2))) dbl_grid_callback(void){
 dbl_grid_hits++;
 equal(CALL(browsedblrow,NUM(dbl_grid)),0,1);
 equal(CALL(browsedblcol,NUM(dbl_grid)),0,0);
 equal(CALL(browsedblrow,NUM(dbl_view)),0,(U)-1);
 Cell ev=text("OnDblClick");
 dbl_desc[0]=(U)mock_scoped_callback;dbl_desc[1]=(U)&dbl_owner;
 equal(CALL(onevent,NUM(dbl_grid),ev,((Cell){7,((U)dbl_desc)|1})),1,0);
 drop(ev);
 return 0;
}
static void test_browse_dblclick(void){
 Cell title=text("B14D6"), ev=text("OnDblClick"), change=text("OnChange"), empty=text("");
 Cell f=CALL(formnew,title,NUM(500),NUM(300));
 Cell b=CALL(browsenew,f,NUM(12),NUM(12),NUM(200),NUM(180));
 Cell g=CALL(dbgridnew,f,NUM(250),NUM(12),NUM(200),NUM(180));
 Cell button=CALL(buttonnew,f,title,NUM(12),NUM(220),NUM(100),NUM(30));
 dbl_child=CALL(formnew,title,NUM(150),NUM(120));
 assert(f.tag==0&&b.tag==0&&g.tag==0&&button.tag==0);
 dbl_form=f.val;dbl_view=b.val;dbl_grid=g.val;
 browse_event_form=f.val;browse_event_control=b.val;
 // Mock intentionally shares list backing store: set two cols/two rows.
 equal(CALL(browseaddcol,b,title,empty,NUM(100),NUM(0)),0,0);
 equal(CALL(browseaddcol,b,title,empty,NUM(100),NUM(0)),0,1);
 // Track per-control columns in runtime; mock global columns reset for grid.
 columns=0;
 equal(CALL(browseaddcol,g,title,empty,NUM(100),NUM(0)),0,0);
 equal(CALL(browseaddcol,g,title,empty,NUM(100),NUM(0)),0,1);
 equal(CALL(browsesetcell,b,NUM(1),NUM(0),title),1,0);
 equal(CALL(onevent,b,ev,((Cell){7,(U)dbl_callback})),1,0);
 equal(CALL(onevent,g,ev,((Cell){7,(U)dbl_grid_callback})),1,0);
 equal(CALL(onevent,b,change,((Cell){7,(U)dbl_changed})),1,0);
 equal(CALL(onevent,button,ev,((Cell){7,(U)dbl_callback})),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(browsedblrow,b),0,(U)-1);
 dbl_notify(b.val,125,25); // not activated yet
 dbl_mode=1;
 equal(CALL(formshowmodal,f),0,0);
 equal(CALL(browsedblrow,b),0,(U)-1);
 assert(dbl_hits==1&&dbl_grid_hits==1&&dbl_change_hits==1&&dbl_owner==0);
 drop(title);drop(ev);drop(change);drop(empty);
 puts("GUI B14D6 double-click event: OK (subitem hit test, scoped payload, nested modal, invalid hits, detach, OnChange)");
}
// B14A: DBGrid uses the same native report-control operations as Browse.
static void test_dbgrid_abi(void){
 Cell title=text("DBGrid DBF"), caption=text("Clave"), empty=text(""), value=text("A001");
 Cell f=CALL(formnew,title,NUM(400),NUM(260));assert(f.tag==0);
 Cell b=CALL(dbgridnew,f,NUM(12),NUM(12),NUM(340),NUM(200));assert(b.tag==0);
 assert(m[b.val].parent==f.val);
 equal(CALL(browsecolcount,b),0,0);
 equal(CALL(browseaddcol,b,caption,empty,NUM(100),NUM(0)),0,0);
 equal(CALL(browsecolcount,b),0,1);
 // Hidden grid load must not show the child; visible loads pair redraw.
 m[b.val].visible=0;
 equal(CALL(browseupdate,b,BOOL(1)),1,0);
 equal(CALL(browsesetcell,b,NUM(0),NUM(0),value),1,0);
 equal(CALL(browseupdate,b,BOOL(0)),1,0);
 assert(redraw_off==0&&redraw_on==0&&!m[b.val].visible);
 equal(CALL(browserowcount,b),0,1);
 equaltext(CALL(browsegetcell,b,NUM(0),NUM(0)),"A001");
 m[b.val].visible=1;
 equal(CALL(browseupdate,b,BOOL(1)),1,0);
 equal(CALL(browseclear,b),1,0);
 equal(CALL(browserowcount,b),0,0);
 equal(CALL(browsesetcell,b,NUM(0),NUM(0),caption),1,0);
 equal(CALL(browseupdate,b,BOOL(0)),1,0);
 assert(redraw_off==1&&redraw_on==1);
 equal(CALL(browserefresh,b),1,0);
 equal(CALL(browseselect,b,NUM(0)),3,1);
 equal(CALL(browsegetselected,b),0,0);
 equaltext(CALL(browsegetcell,b,NUM(0),NUM(0)),"Clave");
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,0);
 // Invalid column is rejected without corrupting data.
 equal(CALL(browsesetcell,b,NUM(0),NUM(1),value),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equaltext(CALL(browsegetcell,b,NUM(0),NUM(0)),"Clave");
 drop(title);drop(caption);drop(empty);drop(value);
 puts("GUI DBGrid ABI B14A: OK (columns, load, clear, redraw, selection, invalid column)");
}
static void test_fix03(void){
 Cell title=text("Fix03"), label=text("Mostrar"), event=text("OnClick"), prop=text("cText"), secret=text("secreto");
 Cell form=CALL(formnew,title,NUM(420),NUM(300));fix03_form=form.val;
 Cell b=CALL(buttonnew,form,label,NUM(10),NUM(10),NUM(80),NUM(25));fix03_button=b.val;
 Cell other=CALL(buttonnew,form,label,NUM(100),NUM(10),NUM(80),NUM(25));fix03_other=other.val;
 Cell pass=CALL(passwordeditnew,form,secret,NUM(10),NUM(40),NUM(120),NUM(25));fix03_password=pass.val;
 Cell reveal=CALL(buttonnew,form,label,NUM(138),NUM(40),NUM(106),NUM(25));fix03_reveal=reveal.val;
 U desc[2]={(U)mock_scoped_callback,(U)&fix03_owner};
 U desc2[2]={(U)mock_scoped_callback,(U)&fix03_owner2};
 equal(CALL(onevent,b,event,((Cell){7,((U)desc)|1})),1,0);
 equal(CALL(onevent,other,event,((Cell){7,((U)desc2)|1})),1,0);
 equal(CALL(bindreveal,pass,reveal),3,1);
 equal(CALL(passwordvisibility,pass,NUM(1)),0,1);
 equaltext(CALL(getprop,reveal,prop),"Ocultar");
 equal(CALL(passwordvisibility,pass,NUM(0)),0,0);
 equaltext(CALL(getprop,reveal,prop),"Mostrar");
 equaltext(CALL(getprop,pass,prop),"secreto");
 // A non-password edit and an already-bound button must not bind.
 equal(CALL(bindreveal,b,reveal),1,0);
 equal(CALL(bindreveal,pass,reveal),1,0);
 fix03_mode=1;
 equal(CALL(formrun,form),1,0);
 assert(fix03_owner==2&&fix03_owner2==1&&!m[fix03_form].alive);
 // Repeated detach is harmless after the form is gone.
 mock_detach_frame(&fix03_owner2);mock_detach_frame(&fix03_owner2);
 drop(title);drop(label);drop(event);drop(prop);drop(secret);
 puts("GUI Fix03 mock: OK (scoped context, repeated clicks, detach, independent owners, password reveal and reset)");
}
typedef struct {unsigned type,id,item,action,state,pad;U hwnd,dc;int rect[4];U data;} PaintItem;
static void expect_button(U form,U button,unsigned state,U fill,U pen,U color,U radius){
 PaintItem item={4,m[button].id,0,1,state,0,button,123,{0,0,100,32},0};
 U old=paint_saved;
 assert(wnd(form,43,item.id,(U)&item)==1);
 assert(paint_fill==fill&&paint_pen==pen&&paint_text==color&&paint_round==radius);
 assert(paint_saved==old+1&&paint_restored==paint_saved&&paint_draws==paint_saved);
}
static void test_dashboard_buttons(void){
 paint_mode=1;
 Cell title=text("Dashboard"), caption=text("Filtrar"), theme=text("DASHBOARD"), classic=text("CLASSIC"), kmanager=text("KMANAGER"), prop=text("nButtonStyle");
 Cell form=CALL(formnew,title,NUM(420),NUM(300));
 Cell button=CALL(buttonnew,form,caption,NUM(10),NUM(10),NUM(100),NUM(32));
 Cell edit=CALL(editnew,form,caption,NUM(10),NUM(60),NUM(100),NUM(32));
 equal(CALL(getprop,button,prop),0,0);
 equal(CALL(settheme,theme),3,1);assert(paint_style==11);
 expect_button(form.val,button.val,0,0xe5464f,0xe5464f,0xffffff,20);
 expect_button(form.val,button.val,1,0xa33037,0xa33037,0xffffff,20);
 equal(CALL(setprop,button,prop,NUM(1)),1,0);
 equal(CALL(getprop,button,prop),0,1);
 expect_button(form.val,button.val,16,0xfff2ee,0xfed2c7,0xa33037,20);assert(paint_focus==1);
 expect_button(form.val,button.val,4,0xf0e8e2,0xf0e8e2,0x8b7464,20);
 equal(CALL(setprop,button,prop,NUM(2)),1,0);
 expect_button(form.val,button.val,0,0xe2e2fe,0xcacafe,0x1b1b99,20);
 equal(CALL(setprop,button,prop,NUM(3)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(setprop,button,prop,NUM(-1)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(setprop,edit,prop,NUM(1)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(getprop,button,prop),0,2);
 equal(CALL(settheme,kmanager),3,1);
 expect_button(form.val,button.val,0,0x685343,0x685343,0xffffff,12);
 equal(CALL(settheme,classic),3,1);assert(paint_style==0);
 equal(CALL(formtheme,form,NUM(5)),3,1);assert(paint_style==11);
 expect_button(form.val,button.val,0,0xe2e2fe,0xcacafe,0x1b1b99,20);
 equal(CALL(formtheme,form,NUM(-1)),3,1);assert(paint_style==0);
 drop(title);drop(caption);drop(theme);drop(classic);drop(kmanager);drop(prop);
 puts("GUI DASHBOARD buttons: OK (palette, roles, press, disabled, focus, invalid properties, legacy and theme overrides)");
}
static void test_remember_user(void){
 Cell title=text("Remember user"),user=text("Alice"),empty=text(""),prop=text("cText"),path=text("remember-test.json");
 Cell form=CALL(formnew,title,NUM(420),NUM(300));
 Cell edit=CALL(editnew,form,user,NUM(10),NUM(10),NUM(100),NUM(24));
 equal(CALL(rememberuser,path,edit,NUM(0)),0,0); // missing file
 equal(CALL(rememberuser,path,edit,NUM(1)),0,1);
 const char *expected="{\"user_utf16\":\"0041006c006900630065\"}";
 assert(remember_exists&&remember_size==strlen(expected)&&!memcmp(remember_file,expected,remember_size)&&!remember_open);
 CALL(setprop,edit,prop,empty);
 equal(CALL(rememberuser,path,edit,NUM(0)),0,1);
 equaltext(CALL(getprop,edit,prop),"Alice");
 equal(CALL(rememberuser,path,edit,NUM(2)),0,1);
 assert(!remember_exists&&!remember_open);
 equal(CALL(rememberuser,path,edit,NUM(2)),0,1); // idempotent delete
 equal(CALL(rememberuser,path,edit,NUM(0)),0,0);
 drop(title);drop(user);drop(empty);drop(prop);drop(path);
 puts("GUI remember-user mock: OK (isolated file, JSON round-trip, deletion)");
}
static void test_resources(void){
 Cell title=text("B15E"), ev=text("OnClick"), face=text("Test");
 Cell keep=CALL(formnew,title,NUM(400),NUM(300));
 Cell gone=CALL(formnew,title,NUM(400),NUM(300));
 Cell img=CALL(imagenew,gone,NUM(1),NUM(1),NUM(50),NUM(40));
 Cell lbl=CALL(labelnew,gone,title,NUM(1),NUM(1),NUM(50),NUM(40));
 equal(CALL(popupmenunew,gone),0,1);
 equal(CALL(imageload,img,title),3,1);
 equaltext(CALL(choosefont,face,NUM(10)),"Test");
 equal(CALL(applyfont,lbl),3,1);
 // Native teardown not initiated from PRG FormClose or modal loop.
 fake_destroy(gone.val);
 assert(bmp_count==1&&bmp_deleted==1&&font_count==1&&font_deleted==1&&popup_destroyed==1);
 equal(CALL(isalive,gone),3,0);
 equal(CALL(isalive,img),3,0);
 equal(CALL(isalive,keep),3,1);
 equal(CALL(recycleprivateform,gone),3,0); // public identity cannot be recycled.
 Cell private=NUM(0);
 for(unsigned i=0;i<160;i++){
  private=CALL(privateformnew,title,NUM(360),NUM(160));
  assert(private.tag==0&&private.val==5);
  U hwnd=count;
  Cell label=CALL(labelnew,private,title,NUM(1),NUM(1),NUM(50),NUM(40));
  Cell entry=CALL(editnew,private,title,NUM(1),NUM(1),NUM(50),NUM(40));
  Cell ok=CALL(buttonnew,private,title,NUM(1),NUM(1),NUM(50),NUM(40));
  Cell cancel=CALL(buttonnew,private,title,NUM(1),NUM(1),NUM(50),NUM(40));
  assert(label.val==6&&entry.val==7&&ok.val==8&&cancel.val==9);
  equal(CALL(onevent,ok,ev,((Cell){7,(U)mock_scoped_callback})),1,0);
  equal(CALL(recycleprivateform,private),3,0); // live tail rejected
  fake_destroy(hwnd);
  equal(CALL(isalive,private),3,0);
  equal(CALL(isalive,ok),3,0);
  equal(CALL(recycleprivateform,private),3,1);
  equal(CALL(isalive,gone),3,0);
  equal(CALL(isalive,keep),3,1);
 }
 // An unrelated allocation prevents reclaiming the private form tail.
 private=CALL(privateformnew,title,NUM(360),NUM(160));
 U hwnd=count;
 Cell other=CALL(formnew,title,NUM(360),NUM(160));
 fake_destroy(hwnd);
 equal(CALL(recycleprivateform,private),3,0);
 equal(CALL(isalive,other),3,1);
 equal(CALL(formclose,other),1,0);
 equal(CALL(formclose,keep),1,0);
 assert(bmp_deleted==1&&font_deleted==1&&popup_destroyed==1);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,0);
 drop(title);drop(ev);drop(face);
 puts("PASS B15E Win64 ABI mock (native cleanup, bounded private tail 160 dialogs/800 controls, stale public IDs, no double release)");
}
int main(int argc,char **argv){
 if(argc>1&&!strcmp(argv[1],"--resources")){test_resources();return 0;}
 if(argc>1&&!strcmp(argv[1],"--remember-user")){test_remember_user();return 0;}
 if(argc>1&&!strcmp(argv[1],"--dashboard-buttons")){test_dashboard_buttons();return 0;}

 test_odbc();
 if(argc>1&&!strcmp(argv[1],"--odbc"))return 0;
 if(argc>1&&!strcmp(argv[1],"--virtual-browse")){test_virtual_browse();return 0;}
 if(argc>1&&!strcmp(argv[1],"--browse-event")){test_browse_event();return 0;}
 if(argc>1&&!strcmp(argv[1],"--browse-dblclick")){test_browse_dblclick();return 0;}
 if(argc>1&&!strcmp(argv[1],"--dbgrid")){test_dbgrid_abi();return 0;}
 if(argc>1&&!strcmp(argv[1],"--fix03")){test_fix03();return 0;}
 if(argc>1&&!strcmp(argv[1],"--modal-stack")){test_modal_stack(1);return 0;}
 if(argc>1&&!strcmp(argv[1],"--modal-quit")){test_modal_stack(2);return 0;}
 (void)argv;
 Cell title=text("Catalogo"), caption=text("Aceptar"), value=text("Articulo"), prop=text("cText"), event=text("OnClick"), checked=text("lChecked"), sel=text("nItemIndex");
 fail_register=1;equal(CALL(formnew,title,NUM(420),NUM(300)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_formstage,0,NULL),0,153);equal(invoke_gui(hbc_fn_hrgui_winerror,0,NULL),0,1234);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);fail_register=0;
 fail_create=1;equal(CALL(formnew,title,NUM(420),NUM(300)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_formstage,0,NULL),0,206);equal(invoke_gui(hbc_fn_hrgui_winerror,0,NULL),0,1234);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);fail_create=0;
 equal(CALL(formnew,title,BOOL(1),NUM(300)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_formstage,0,NULL),0,204);equal(CALL(formargtag,NUM(2)),0,3);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 Cell form=CALL(formnew,title,NUM(420),NUM(300));equal(form,0,1);
 equal(invoke_gui(hbc_fn_hrgui_formstage,0,NULL),0,0);
 equal(CALL(formargtag,NUM(1)),0,4);equal(CALL(formargtag,NUM(2)),0,0);
 Cell button=CALL(buttonnew,form,caption,NUM(20),NUM(10),NUM(100),NUM(32));equal(button,0,2);target=button.val;
 Cell edit=CALL(editnew,form,value,NUM(10),NUM(60),NUM(150),NUM(24));equal(edit,0,3);
 equaltext(CALL(getprop,edit,prop),"Articulo");
 equal(CALL(setprop,edit,prop,caption),1,0);equaltext(CALL(getprop,edit,prop),"Aceptar");
 if(argc>1 && !strcmp(argv[1],"--window-layout")){
  // The form remains hidden until the first normal or modal show.
  assert(!m[form.val].visible);
  equal(CALL(formcenter,form),3,1);
  assert(m[form.val].rect[0]==-630&&m[form.val].rect[1]==190);
  Cell label=CALL(labelnew,form,caption,NUM(10),NUM(90),NUM(100),NUM(20));
  Cell group=CALL(groupboxnew,form,caption,NUM(5),NUM(80),NUM(200),NUM(80));
  equal(CALL(formautolayout,form),3,1);
  assert(wnd(form.val,312,123,label.val)==555);
  assert(wnd(form.val,309,123,group.val)==555);
  assert(label_bkmode==1&&label_textcolor==0x123456&&label_brush_calls==2);
  // Do not force the transparent style onto edits or ordinary push buttons.
  assert(wnd(form.val,312,123,edit.val)==0);
  assert(wnd(form.val,309,123,button.val)==0);
  assert(label_brush_calls==2);
  equal(CALL(formmaximize,form),3,1);
  assert(!m[form.val].visible);
  equal(CALL(formshow,form),1,0);
  assert(shown==3&&m[form.val].rect[0]==-840);
  assert(m[button.val].rect[0]==40&&m[button.val].rect[1]==20);
  assert(m[button.val].rect[2]-m[button.val].rect[0]==200);
  assert(m[button.val].rect[3]-m[button.val].rect[1]==64);
  // Resizing and restoring is computed from the immutable design snapshot.
  wnd(form.val,5,0,((U)450<<16)|630);
  assert(m[button.val].rect[0]==30&&m[button.val].rect[1]==15);
  assert(m[button.val].rect[2]-m[button.val].rect[0]==150);
  wnd(form.val,5,1,0);
  assert(m[button.val].rect[0]==30);
  wnd(form.val,5,0,((U)300<<16)|420);
  assert(m[button.val].rect[0]==20&&m[button.val].rect[1]==10);
  assert(m[button.val].rect[2]-m[button.val].rect[0]==100);
  // The modal loop must also honor the pending maximize mode.
  modal_cell=CALL(formnew,title,NUM(420),NUM(300));
  modal_hwnd=modal_cell.val;
  equal(CALL(formmaximize,modal_cell),3,1);
  modal_active=1;
  equal(CALL(formshowmodal,modal_cell),0,7);
  assert(shown==3&&!m[modal_hwnd].alive);
  modal_active=0;
  drop(title);drop(caption);drop(value);drop(prop);drop(event);drop(checked);drop(sel);
  puts("GUI window layout mock: OK (monitor work area, label transparency, auto-layout, maximize, restore and modal)");
  return 0;
 }
 if(argc>1){
  assert(!(last_style&32));
  Cell password=CALL(passwordeditnew,form,caption,NUM(1),NUM(1),NUM(120),NUM(24));assert(password.tag==0 && (last_style&32));
  equaltext(CALL(getprop,password,prop),"Aceptar");
  equal(CALL(passwordvisibility,password,NUM(2)),0,1);
  assert(m[password.val].passwordchar==0);
  equaltext(CALL(getprop,password,prop),"Aceptar");
  equal(CALL(passwordvisibility,password,NUM(2)),0,0);
  assert(m[password.val].passwordchar==42);
  equal(CALL(passwordvisibility,password,NUM(1)),0,1);
  equal(CALL(passwordvisibility,password,NUM(0)),0,0);
  equaltext(CALL(getprop,password,prop),"Aceptar");
  equal(CALL(msgstop,caption),1,0);assert(last_message_flags==16);
  equal(CALL(msginfo,caption),1,0);assert(last_message_flags==64);
  drop(title);drop(caption);drop(value);drop(prop);drop(event);drop(checked);drop(sel);
  puts("GUI login mock: OK (ES_PASSWORD, cText, MB_ICONERROR, MsgInfo)");
  return 0;
 }

 Cell cb=CALL(checkboxnew,form,caption,NUM(10),NUM(100),NUM(100),NUM(30));equal(cb,0,4);
 equal(CALL(setprop,cb,checked,BOOL(1)),1,0);equal(CALL(getprop,cb,checked),3,1);
 Cell combo=CALL(comboboxnew,form,NUM(10),NUM(140),NUM(180),NUM(100));equal(combo,0,5);
 equal(CALL(comboadditem,combo,caption),1,0);equal(CALL(combosetindex,combo,NUM(1)),1,0);equal(CALL(getprop,combo,sel),0,1);
 equal(CALL(setprop,combo,sel,NUM(2)),1,0);equal(CALL(getprop,combo,sel),0,2);
 Cell br=CALL(browsenew,form,NUM(10),NUM(200),NUM(200),NUM(80));equal(br,0,6);
 // Fix08a: hidden and wrong-kind handles must not change visibility.
 m[br.val].visible=0;
 equal(CALL(browseupdate,br,BOOL(1)),1,0);
 equal(CALL(browseupdate,br,BOOL(0)),1,0);
 assert(redraw_off==0&&redraw_on==0);
 equal(CALL(browseupdate,edit,BOOL(1)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 m[br.val].visible=1;
 equal(CALL(browseupdate,br,BOOL(1)),1,0);
 equal(CALL(browseupdate,br,BOOL(1)),1,0);
 assert(redraw_off==1&&redraw_on==0);
 Cell empty=text("");
 equal(CALL(browseaddcol,br,caption,empty,NUM(100),NUM(0)),0,0);
 equal(CALL(browseaddcol,br,value,empty,NUM(100),NUM(0)),0,1);
 equal(CALL(browsecolcount,br),0,2);
 equal(CALL(browsesetcell,br,NUM(0),NUM(1),value),1,0);
 equaltext(CALL(browsegetcell,br,NUM(0),NUM(1)),"Articulo");
 equal(CALL(browseupdate,br,BOOL(0)),1,0);
 assert(redraw_off==1&&redraw_on==0);
 equal(CALL(browseupdate,br,BOOL(0)),1,0);
 equal(CALL(browseupdate,br,BOOL(0)),1,0);
 assert(redraw_off==1&&redraw_on==1);
 drop(empty);
 Cell theme=text("KMANAGER"), classic=text("CLASSIC"), dark=text("DARK");
 equal(CALL(settheme,theme),3,1);
 equal(CALL(formtheme,form,NUM(3)),3,1);
 equal(CALL(settheme,classic),3,1);
 equal(CALL(formtheme,form,NUM(-1)),3,1);
 equal(CALL(settheme,dark),3,1);
 equal(CALL(settheme,classic),3,1);
 equaltext(CALL(browsegetcell,br,NUM(0),NUM(1)),"Articulo");
 drop(theme);drop(classic);drop(dark);
 equal(CALL(onevent,button,event,((Cell){7,(U)clicked})),1,0);
 equal(CALL(msgyesno,title),3,1);
 equal(CALL(combogetcount,combo),0,1);equaltext(CALL(combogetitem,combo,NUM(1)),"Aceptar");
 equal(CALL(combodelete,combo,NUM(1)),0,0);
 Cell items=text("aItems"), values=text("Uno|Dos"), left=text("nLeft"), width=text("nWidth"), tabs=text("aTabs");
 equal(CALL(setprop,combo,items,values),1,0);equal(CALL(combogetcount,combo),0,2);equaltext(CALL(combogetitem,combo,NUM(2)),"Dos");
 equal(CALL(setprop,edit,left,NUM(42)),1,0);equal(CALL(getprop,edit,left),0,42);equal(CALL(getprop,edit,width),0,150);
 equal(CALL(browserowcount,br),0,1);equal(CALL(browsedeleterow,br,NUM(0)),3,1);
 equal(CALL(browserowcount,br),0,0);
 Cell tree=CALL(treeviewnew,form,NUM(0),NUM(0),NUM(100),NUM(100));assert(tree.tag==0);
 Cell root=CALL(treeadd,tree,NUM(0),caption);equal(root,0,1);
 Cell child=CALL(treeadd,tree,root,value);equal(child,0,2);
 equal(CALL(treeselect,tree,child),3,1);equal(CALL(treegetselected,tree),0,2);
 equal(CALL(treeexpand,tree,root),3,1);equal(CALL(treeclear,tree),1,0);
 Cell tab=CALL(tabcontrolnew,form,NUM(0),NUM(0),NUM(100),NUM(100));assert(tab.tag==0);
 equal(CALL(tabadd,tab,caption),0,0);equal(CALL(tabadd,tab,value),0,1);
 equal(CALL(tabcontrolsetsel,tab,NUM(1)),1,0);equal(CALL(tabgetsel,tab),0,1);equal(CALL(setprop,tab,tabs,values),1,0);drop(items);drop(values);drop(left);drop(width);drop(tabs);
 Cell vis=text("lVisible"), ncols=text("nColCount"), nrows=text("nRowCount");
 Cell page1=CALL(labelnew,form,caption,NUM(5),NUM(25),NUM(80),NUM(20));
 equal(CALL(setctrlowner,page1,tab,NUM(0)),1,0);
 equal(CALL(getctrlowner,page1),0,tab.val);equal(CALL(getctrlpage,page1),0,0);
 equal(CALL(setpendingpageowner,tab,NUM(1)),1,0);
 Cell page2=CALL(labelnew,form,value,NUM(5),NUM(25),NUM(80),NUM(20));
 equal(CALL(getctrlowner,page2),0,tab.val);equal(CALL(getctrlpage,page2),0,1);
 equal(CALL(tabcontrolsetsel,tab,NUM(0)),1,0);
 equal(CALL(getprop,page1,vis),3,1);equal(CALL(getprop,page2,vis),3,0);
 equal(CALL(setprop,page2,vis,BOOL(0)),1,0);
 equal(CALL(tabcontrolsetsel,tab,NUM(1)),1,0);
 equal(CALL(getprop,page1,vis),3,0);equal(CALL(getprop,page2,vis),3,0);
 equal(CALL(setprop,page2,vis,BOOL(1)),1,0);equal(CALL(getprop,page2,vis),3,1);
 // Real WM_NOTIFY path, without any callback registered.
 U note[3]={tab.val,tab.val,(U)(int64_t)-551};m[tab.val].selected=0;
 wnd(form.val,78,0,(U)note);
 equal(CALL(getprop,page1,vis),3,1);equal(CALL(getprop,page2,vis),3,0);
 equal(CALL(setctrlowner,page1,NUM(0),NUM(0)),1,0);
 equal(CALL(getctrlowner,page1),0,0);
 // Mock uses one global list backing store; reset it before a separate grid.
 columns=rows=0;memset(grid,0,sizeof(grid));
 Cell matrix=CALL(stringgridnew,form,NUM(5),NUM(5),NUM(100),NUM(100),NUM(2),NUM(3));assert(matrix.tag==0);
 equal(CALL(getprop,matrix,ncols),0,2);equal(CALL(getprop,matrix,nrows),0,3);
 equal(CALL(gridsetcell,matrix,NUM(1),NUM(2),value),1,0);
 equaltext(CALL(gridgetcell,matrix,NUM(1),NUM(2)),"Articulo");
 equaltext(CALL(gridgetcell,matrix,NUM(0),NUM(0)),"");
 equal(CALL(gridsetcell,matrix,NUM(2),NUM(0),value),1,0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 drop(vis);drop(ncols);drop(nrows);
 Cell mask=text("99-AA"), maskprop=text("cEditMask"), good=text("12-AB"), bad=text("AB-12"), alt=text("XX"), longmask=text("9999999999999999999999999999999999999999999999999999999999999999");
 Cell masked=CALL(maskeditnew,form,mask,NUM(5),NUM(5),NUM(100),NUM(25));assert(masked.tag==0);
 equaltext(CALL(getprop,masked,maskprop),"99-AA");
 equal(CALL(maskvalid,masked),3,0);
 equal(CALL(setprop,masked,prop,good),1,0);equal(CALL(maskvalid,masked),3,1);
 equal(CALL(setprop,masked,prop,bad),1,0);equal(CALL(maskvalid,masked),3,0);
 equal(CALL(setprop,masked,maskprop,alt),1,0);equaltext(CALL(getprop,masked,maskprop),"XX");
 equal(CALL(setprop,masked,maskprop,longmask),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equaltext(CALL(getprop,masked,maskprop),"XX");
 drop(mask);drop(maskprop);drop(good);drop(bad);drop(alt);drop(longmask);
 Cell panel=CALL(panelnew,form,NUM(5),NUM(5),NUM(200),NUM(180));assert(panel.tag==0);
 Cell nested=CALL(panelnew,panel,NUM(5),NUM(5),NUM(150),NUM(140));assert(nested.tag==0);
 Cell dtext=CALL(dbtextnew,nested,caption,NUM(5),NUM(5),NUM(100),NUM(20));assert(dtext.tag==0);
 Cell panelbutton=CALL(buttonnew,nested,caption,NUM(5),NUM(30),NUM(100),NUM(20));assert(panelbutton.tag==0);panel_target=count;root_id=form.val;
 equal(CALL(onevent,panelbutton,event,((Cell){7,(U)panelclicked})),1,0);
 Cell dedit=CALL(dbeditnew,panel,value,NUM(5),NUM(10),NUM(100),NUM(20));assert(dedit.tag==0);
 Cell dcombo=CALL(dbcombonew,panel,NUM(5),NUM(40),NUM(100),NUM(100));assert(dcombo.tag==0);
 Cell dcheck=CALL(dbchecknew,panel,caption,NUM(5),NUM(80),NUM(100),NUM(20));assert(dcheck.tag==0);
 equal(CALL(dbbind,dtext,NUM(1),NUM(1)),3,1);equal(CALL(dbbind,dedit,NUM(2),NUM(2)),3,1);
 equal(CALL(dbbind,dcombo,NUM(3),NUM(3)),3,1);equal(CALL(dbbind,dcheck,NUM(4),NUM(4)),3,1);
 equal(CALL(dbnext,form,NUM(0)),0,dtext.val);equal(CALL(dbnext,form,dtext),0,dedit.val);
 equal(CALL(dbnext,form,dedit),0,dcombo.val);equal(CALL(dbnext,form,dcombo),0,dcheck.val);
 equal(CALL(dbnext,form,dcheck),0,0);equal(CALL(dbfield,dedit),0,2);equal(CALL(dbmode,dcheck),0,4);
 equal(CALL(dbunbind,dcombo),3,1);equal(CALL(dbnext,form,dedit),0,dcheck.val);equal(CALL(dbbind,dcombo,NUM(3),NUM(3)),3,1);
 equal(CALL(dbbind,dtext,NUM(1),NUM(2)),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 Cell needle=text("ticu"), repl=text("TICU"), missing=text("xyz"), face=text("Arial");
 equal(CALL(findtext,dedit,needle,NUM(0)),0,2);
 equal(CALL(replacetext,dedit,needle,repl,NUM(0)),0,2);
 equaltext(CALL(getprop,dedit,prop),"ArTICUlo");
 equal(CALL(findtext,dedit,missing,NUM(0)),0,(U)-1);
 equaltext(CALL(choosefont,face,NUM(10)),"Test");equal(invoke_gui(hbc_fn_hrgui_fontpoint10,0,NULL),0,140);
 equal(invoke_gui(hbc_fn_hrgui_fontcolor,0,NULL),0,0x123456);equal(invoke_gui(hbc_fn_hrgui_fontstyle,0,NULL),0,3);
 equal(CALL(applyfont,dedit),3,1);equal(CALL(applyfont,dedit),3,1);assert(font_deleted==1);
 dialog_cancel=1;equaltext(CALL(choosefont,face,NUM(10)),"");dialog_cancel=0;
 equal(CALL(printtext,title,value),3,1);assert(print_calls==5&&print_frees==2&&print_dc_deleted==1);
 print_mode=1;equal(CALL(printtext,title,value),3,0);assert(print_frees==4);
 print_mode=2;equal(CALL(printtext,title,value),1,0);assert(print_aborts==1&&print_frees==6&&print_dc_deleted==2);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);print_mode=0;
 Cell heading=text("Head A"), heading2=text("Head B"), body=text("one\r\ntwo\nthree");
 equal(CALL(browsesetheader,matrix,NUM(0),heading),3,1);
 equal(CALL(browsesetheader,matrix,NUM(1),heading2),3,1);
 equaltext(CALL(browsegetheader,matrix,NUM(0)),"Head A");
 equal(CALL(browsestyle,matrix,BOOL(1),BOOL(1)),3,1);
 equal(CALL(browsecolors,matrix,NUM(0x332211),NUM(0xfefefe)),3,1);
 equal(CALL(browseselect,matrix,NUM(2)),3,1);
 equal(CALL(browsegetselected,matrix),0,2);
 equal(CALL(browseselect,matrix,NUM(-1)),3,1);
 equal(CALL(browsegetselected,matrix),0,(U)-1);
 equal(CALL(browseselect,matrix,NUM(3)),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 for(U r=0;r<3;r++)for(U c=0;c<2;c++)equal(CALL(gridsetcell,matrix,NUM(c),NUM(r),value),1,0);
 widths[0]=100;widths[1]=300;formats[1]=1;report_unequal=1;report_right=0;
 report_pages=report_draws=report_headings=0;
 equal(CALL(printbrowse,matrix,title,NUM(2)),3,1);
 assert(report_pages==2&&report_draws==12&&report_headings==4&&report_right==5&&print_frees==8&&print_dc_deleted==3);report_unequal=0;
 report_pages=report_draws=0;
 equal(CALL(printreport,title,body,NUM(2)),3,1);
 assert(report_pages==2&&report_draws==5&&print_frees==10&&print_dc_deleted==4);
 print_mode=1;equal(CALL(printreport,title,body,NUM(2)),3,0);print_mode=0;
 assert(print_frees==12&&print_dc_deleted==4);
 report_fail=1;equal(CALL(printbrowse,matrix,title,NUM(2)),1,0);report_fail=0;
 assert(print_aborts==2&&print_frees==14&&print_dc_deleted==5);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(printreport,title,body,NUM(0)),3,1);
 assert(print_frees==16&&print_dc_deleted==6);
 drop(heading);drop(heading2);drop(body);

 // WebView missing loader, then asynchronous queued navigation.
 missing_loader=1;equal(CALL(webviewnew,form,NUM(1),NUM(1),NUM(100),NUM(100)),1,0);
 equal(invoke_gui(hbc_fn_hrgui_weblasterror,0,NULL),0,(U)(int64_t)(int32_t)0x8007007e);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);missing_loader=0;
 Cell wv=CALL(webviewnew,form,NUM(1),NUM(1),NUM(100),NUM(100));assert(wv.tag==0);
 U wh=count;equal(CALL(webviewstatus,wv),0,1);assert(pending_env&&web_init_calls==1);
 Cell weburl=text("https://example.invalid"), webhtml=text("<p>hello</p>"), webempty=text(""), js=text("1+2");
 equal(CALL(webviewload,wv,weburl),3,1);equal(CALL(webviewloadhtml,wv,webhtml,webempty),3,1);
 assert(!web_value_calls);cb_done(&pending_env,0,&env_obj);assert(pending_ctrl&&web_hwnd==wh);
 cb_done(&pending_ctrl,0,&ctrl_obj);equal(CALL(webviewstatus,wv),0,2);assert(web_value_calls==1&&web_nav_kind==2&&web_last[0]=='<'&&web_last[2]=='>');
 assert(ctrl_obj.refs==2&&web_obj.refs==2&&web_bounds_calls==1);
 wnd(wh,5,0,0);assert(web_bounds_calls==2);
 equal(CALL(webviewload,wv,weburl),3,1);assert(web_nav_kind==1&&web_last[0]=='h');
 equal(CALL(webviewdemo,wv,NUM(1)),3,1);assert(web_nav_kind==2&&web_last[0]=='<');
 equal(CALL(webviewdemo,wv,NUM(2)),3,1);equal(CALL(webviewdemo,wv,NUM(3)),3,1);
 equal(CALL(webviewgoback,wv),3,1);equal(CALL(webviewgoforward,wv),3,1);
 equal(CALL(webviewreload,wv),3,1);equal(CALL(webviewstop,wv),3,1);
 equal(CALL(webviewcangoback,wv),3,1);equal(CALL(webviewcangoforward,wv),3,0);
 equaltext(CALL(webviewgeturl,wv),"about:blank");
 equal(CALL(webviewevaljs,wv,js),3,1);equal(CALL(webscriptstatus,wv),0,1);
 equal(CALL(webviewevaljs,wv,js),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 W json[]={'3',0};cb_done(&pending_script,0,json);equal(CALL(webscriptstatus,wv),0,2);equaltext(CALL(webscriptresult,wv),"3");
 assert(web_back_calls==1&&web_forward_calls==1&&web_reload_calls==1&&web_stop_calls==1&&web_eval_calls==1);
 fake_destroy(wh);assert(web_close_calls==1&&ctrl_obj.refs==1&&web_obj.refs==1);
 // Close while asynchronous controller creation is pending.
 Cell late=CALL(webviewnew,form,NUM(1),NUM(1),NUM(100),NUM(100));assert(late.tag==0);wh=count;
 cb_done(&pending_env,0,&env_obj);assert(pending_ctrl);fake_destroy(wh);cb_done(&pending_ctrl,0,&ctrl_obj);
 assert(web_close_calls==2&&ctrl_obj.refs==1&&web_obj.refs==1);
 Cell failweb=CALL(webviewnew,form,NUM(1),NUM(1),NUM(100),NUM(100));assert(failweb.tag==0);wh=count;
 cb_done(&pending_env,0x80004005,NULL);equal(CALL(webviewstatus,failweb),0,(U)-1);equal(CALL(webviewerror,failweb),0,(U)(int64_t)(int32_t)0x80004005);
 fake_destroy(wh);
 drop(weburl);drop(webhtml);drop(webempty);drop(js);
 drop(needle);drop(repl);drop(missing);drop(face);
 equal(invoke_gui(hbc_fn_hrgui_activeform,0,NULL),0,0);
 Cell date=CALL(datetimepickernew,form,NUM(0),NUM(0),NUM(100),NUM(100));assert(date.tag==0);
 equal(CALL(dateset,date,NUM(2026),NUM(12),NUM(25)),3,1);equal(CALL(dateget,date),0,20261225);
 Cell progress=CALL(progressbarnew,form,NUM(0),NUM(0),NUM(100),NUM(100));assert(progress.tag==0);
 equal(CALL(progressset,progress,NUM(55)),1,0);equal(CALL(progressget,progress),0,55);
 equal(CALL(move,progress,NUM(1),NUM(2),NUM(3),NUM(4)),3,1);
 Cell onChange=text("OnChange"),onTimer=text("OnTimer"),enabled=text("lEnabled"),interval=text("nInterval");
 change_target=edit.val;equal(CALL(onevent,edit,onChange,((Cell){7,(U)changed})),1,0);
 Cell timer=CALL(timernew,form,NUM(500));assert(timer.tag==0);equal(CALL(onevent,timer,onTimer,((Cell){7,(U)timed})),1,0);
 equal(CALL(getprop,timer,interval),0,500);equal(CALL(setprop,timer,interval,NUM(1000)),1,0);
 equal(CALL(getprop,timer,interval),0,1000);equal(CALL(setprop,timer,enabled,BOOL(0)),1,0);
 equal(CALL(getprop,timer,enabled),3,0);equal(CALL(setprop,timer,enabled,BOOL(1)),1,0);
 // Fix07a: the shared TControl handle is checked by the native API.
 U before_menu=menu_next;
 equal(CALL(menubarcreate,edit),1,0);
 assert(menu_next==before_menu&&m[edit.val].menu==0);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(CALL(menubarcreate,form),1,0);
 U attached_menu=m[form.val].menu;
 assert(attached_menu&&menu_next==before_menu+1);
 equal(CALL(menubarcreate,form),1,0);
 assert(m[form.val].menu==attached_menu&&menu_next==before_menu+1);
 Cell popup=CALL(menupopupadd,form,title);equal(popup,0,1);
 Cell cmd=CALL(menuitemaddex,form,popup,caption,((Cell){7,(U)menued}));assert(cmd.tag==0 && cmd.val==menu_cmd);
 equal(CALL(menusepadd,form,popup),1,0);
 U main_cmd=menu_cmd;
 Cell ctx=CALL(popupmenunew,form);assert(ctx.tag==0);
 Cell ctx_cmd=CALL(menuitemaddex,form,ctx,caption,((Cell){7,(U)popuped}));assert(ctx_cmd.tag==0);
 equal(CALL(popupmenushow,ctx),0,ctx_cmd.val);assert(popup_hits==1);
 popup_cancel=1;equal(CALL(popupmenushow,ctx),0,0);popup_cancel=0;menu_cmd=main_cmd;

 equal(CALL(statusbarcreate,form),1,0);equal(CALL(statusparts,form,NUM(200)),1,0);equal(CALL(statusbarsettext,form,NUM(0),title),1,0);
 Cell toolbar=CALL(toolbarnew,form);assert(toolbar.tag==0);
 equal(CALL(toolbtnadd,toolbar,caption,value),0,0);equal(CALL(toolbtnonclick,toolbar,NUM(0),((Cell){7,(U)tooled})),1,0);
 equal(CALL(toolbtnaddsep,toolbar),1,0);
 Cell image=CALL(imagenew,form,NUM(0),NUM(0),NUM(50),NUM(50));assert(image.tag==0);
 equal(CALL(imageload,image,title),3,1);equal(CALL(imageload,image,title),3,1);assert(bmp_deleted==1);
 equaltext(CALL(openfile,title),"C:/x.txt");equaltext(CALL(savefile,title),"C:/x.txt");
 dialog_cancel=1;equaltext(CALL(openfile,title),"");dialog_cancel=0;equal(CALL(choosecolor,NUM(0)),0,0x123456);
 modal_cell=CALL(formnew,title,NUM(200),NUM(100));assert(modal_cell.tag==0);modal_hwnd=count;
 drop(onChange);drop(onTimer);drop(enabled);drop(interval);

 equal(CALL(formrun,form),1,0);assert(clicks==1 && shown==5 && change_hits==1 && timer_hits==1 && menu_hits==1 && toolbar_hits==1 && bmp_deleted==2 && font_deleted==2 && panel_hits==1);equal(CALL(formresult,modal_cell),0,7);
 assert(popup_destroyed>=1);equal(CALL(getprop,dedit,prop),1,0);
 equal(CALL(getprop,edit,prop),1,0);equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,1);
 equal(invoke_gui(hbc_fn_hrgui_error,0,NULL),0,0);
 drop(title);drop(caption);drop(value);drop(prop);drop(event);drop(checked);drop(sel);
 puts("GUI mock ABI V6: OK (V1 + combo, tree, tabs, date, progress, timer, menu, toolbar, status, events, modal result, image cleanup, native dialog ABI, tab ownership, string grid, mask, nested panels, bindings, find/replace, font, print, popup, Browse selection/colors/headers, multipage reports, WebView2 async COM mock)");
}
