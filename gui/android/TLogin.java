package org.harbourrust.login;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.SharedPreferences;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.WindowInsets;
import android.widget.*;

/** Native Android presentation backend for the TLogin preview. */
public final class TLogin extends Activity {
    private static final int NAVY=0xff14243c, BLUE=0xff245bd5, INK=0xff17263c,
        MUTED=0xff52647c, WHITE=0xffffffff, BG=0xffeef3f9, BORDER=0xffcbd5e1;
    private EditText user, pass;
    private CheckBox remember;
    private int attempts;
    private SharedPreferences prefs;
    private int dp(float n) { return Math.round(n*getResources().getDisplayMetrics().density); }
    private GradientDrawable shape(int color,int radius,int stroke) {
        GradientDrawable d=new GradientDrawable(); d.setColor(color); d.setCornerRadius(dp(radius));
        if(stroke!=0) d.setStroke(dp(1),stroke); return d;
    }
    private TextView text(String value,int size,int color,boolean bold) {
        TextView t=new TextView(this); t.setText(value); t.setTextSize(size); t.setTextColor(color);
        if(bold) t.setTypeface(Typeface.DEFAULT,Typeface.BOLD); return t;
    }
    private void add(LinearLayout parent,View v,int top) {
        LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2); p.topMargin=dp(top); parent.addView(v,p);
    }
    private LinearLayout column() { LinearLayout l=new LinearLayout(this); l.setOrientation(LinearLayout.VERTICAL); return l; }
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        //getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE);
        getWindow().setSoftInputMode(android.view.WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        setTitle(LoginConfig.TITLE);
        prefs=getSharedPreferences("hr_login",MODE_PRIVATE);
        attempts=state==null?0:state.getInt("attempts");
        ScrollView scroll=new ScrollView(this); scroll.setFillViewport(true); scroll.setBackgroundColor(BG);
        LinearLayout outer=column(); outer.setGravity(Gravity.CENTER); outer.setPadding(dp(20),dp(24),dp(20),dp(24));
        scroll.addView(outer,new ScrollView.LayoutParams(-1,-1));
        scroll.setOnApplyWindowInsetsListener((v,insets)-> {
            if(android.os.Build.VERSION.SDK_INT>=30) {
                android.graphics.Insets bars=insets.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout()|WindowInsets.Type.ime());
                v.setPadding(bars.left,bars.top,bars.right,bars.bottom);
            } else v.setPadding(insets.getSystemWindowInsetLeft(),insets.getSystemWindowInsetTop(),insets.getSystemWindowInsetRight(),insets.getSystemWindowInsetBottom());
            return insets.consumeSystemWindowInsets();
        });
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR|View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);
        LinearLayout panel=column(); panel.setBackground(shape(WHITE,24,0)); panel.setClipToOutline(true); panel.setElevation(dp(5));
        int available=getResources().getDisplayMetrics().widthPixels-dp(40);
        outer.addView(panel,new LinearLayout.LayoutParams(Math.max(dp(1),Math.min(dp(440),available)),-2));
        LinearLayout header=column(); header.setBackgroundColor(NAVY); header.setPadding(dp(24),dp(24),dp(24),dp(24));
        TextView mark=text("HR",22,NAVY,true); mark.setGravity(Gravity.CENTER); mark.setBackground(shape(WHITE,14,0));
        header.addView(mark,new LinearLayout.LayoutParams(dp(52),dp(52)));
        add(header,text("HARBOURRUST",12,0xffa8c5ff,true),16);
        add(header,text(LoginConfig.TITLE,25,WHITE,true),5);
        add(header,text("Acceso a la aplicación",14,0xffd0dcec,false),6); add(panel,header,0);
        LinearLayout form=column(); form.setPadding(dp(24),dp(22),dp(24),dp(22)); add(panel,form,0);
        add(form,text("Usuario",14,INK,true),0); user=field("Escribe tu usuario",false); user.setId(1001); add(form,user,8);
        add(form,text("Contraseña",14,INK,true),18); pass=field("Escribe tu contraseña",true); pass.setSaveEnabled(false); add(form,pass,8);
        if(LoginConfig.SHOW) {
            CheckBox reveal=check("Mostrar contraseña"); add(form,reveal,4);
            reveal.setOnCheckedChangeListener((v,on)-> {pass.setInputType(InputType.TYPE_CLASS_TEXT|(on?InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD:InputType.TYPE_TEXT_VARIATION_PASSWORD)); pass.setTypeface(Typeface.DEFAULT); pass.setSelection(pass.length());});
        }
        if(LoginConfig.REMEMBER) {
            remember=check("Recordar usuario"); remember.setId(1002); add(form,remember,0);
            user.setText(prefs.getString("user","")); remember.setChecked(prefs.contains("user"));
            remember.setOnCheckedChangeListener((v,on)->{if(!on)prefs.edit().remove("user").apply();});
        }
        add(form,button("Ingresar",true,v->submit()),18);
        add(form,button("Cancelar",false,v->finish()),10);
        if(LoginConfig.RECOVERY) {
            Button recover=button("Olvidé mi clave",false,v->{pass.setText("");new AlertDialog.Builder(this).setMessage("Servicio de recuperación no configurado. No se envió ningún código.").setPositiveButton("Aceptar",null).show();});
            recover.setBackgroundTintList(ColorStateList.valueOf(WHITE)); add(form,recover,8);
        }
        TextView footer=text("HarbourRust  ·  Android nativo",12,MUTED,false); footer.setGravity(Gravity.CENTER); add(form,footer,18);
        outer.setFocusableInTouchMode(true); outer.requestFocus(); setContentView(scroll); scroll.requestApplyInsets();
    }
    private EditText field(String hint,boolean secret) {
        EditText e=new EditText(this); e.setHint(hint); e.setSingleLine(true); e.setTextSize(16); e.setTextColor(INK); e.setHintTextColor(MUTED);
        e.setInputType(InputType.TYPE_CLASS_TEXT|(secret?InputType.TYPE_TEXT_VARIATION_PASSWORD:0)); e.setTypeface(Typeface.DEFAULT);
        e.setPadding(dp(14),dp(12),dp(14),dp(12)); e.setMinHeight(dp(54));
        e.setBackground(shape(0xfff8fafc,12,BORDER)); e.setOnFocusChangeListener((v,on)->e.setBackground(shape(0xfff8fafc,12,on?BLUE:BORDER))); return e;
    }
    private CheckBox check(String title) { CheckBox c=new CheckBox(this); c.setText(title); c.setTextColor(INK); c.setTextSize(14); c.setMinHeight(dp(48)); c.setButtonTintList(ColorStateList.valueOf(BLUE)); return c; }
    private Button button(String title,boolean primary,View.OnClickListener action) {
        Button b=new Button(this); b.setText(title); b.setAllCaps(false); b.setTextSize(16); b.setTypeface(Typeface.DEFAULT,Typeface.BOLD); b.setTextColor(primary?WHITE:BLUE); b.setMinHeight(dp(52));
        b.setBackground(new android.graphics.drawable.RippleDrawable(ColorStateList.valueOf(0x22000000),shape(primary?BLUE:WHITE,12,primary?0:BORDER),null)); b.setElevation(0); b.setOnClickListener(action); return b;
    }
    private void submit() {
        if(remember!=null&&remember.isChecked())prefs.edit().putString("user",user.getText().toString()).apply();
        pass.setText(""); attempts++; boolean limit=attempts>=LoginConfig.MAX_ATTEMPTS;
        AlertDialog d=new AlertDialog.Builder(this).setMessage("Credenciales incorrectas").setPositiveButton("Aceptar",(x,y)->{if(limit)finish();}).create();
        if(limit)d.setOnCancelListener(x->finish()); d.show();
    }
    @Override protected void onSaveInstanceState(Bundle state){super.onSaveInstanceState(state);state.putInt("attempts",attempts);}
}
