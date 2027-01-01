// Exercises the actual conversion assembly with simulated Win64 OLE APIs.
// This is not a test of the Windows implementation of those APIs.
#include <assert.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#define MS __attribute__((ms_abi))
typedef struct { uint64_t tag, val; } Cell;
typedef struct { uint16_t vt; uint8_t scale, sign; uint32_t hi; uint64_t lo; uint64_t tail; } Variant;
_Static_assert(sizeof(Variant)==24,"Win64 VARIANT size");
extern Cell hrcom_from_variant(const Variant *);
extern uint64_t hrcom_error;
extern void *hrcom_api_VariantTimeToSystemTime, *hrcom_api_VarR8FromCy, *hrcom_api_VarR8FromDec;
static uint64_t item[2];
static unsigned date_calls, currency_calls, decimal_calls;
Cell hbc_float_new(uint64_t bits,uint64_t meta) { item[0]=bits;item[1]=meta;return (Cell){UINT64_C(0x8000000000000005),(uintptr_t)item}; }
Cell hrcom_from_bstr(void){assert(0);return (Cell){1,0};}
Cell hrcom_register(void){assert(0);return (Cell){1,0};}
static int MS date_api(double date, uint16_t *out) {
    ++date_calls;
    if(date!=46023.5)return 0;
    const uint16_t systemtime[]={2026,1,4,1,12,0,0,0};
    memcpy(out,systemtime,sizeof systemtime);return 1;
}
static int MS cy_api(int64_t cy,double *out) { ++currency_calls;*out=(double)cy/10000.;return 0; }
static int MS dec_api(const Variant *v,double *out) {
    ++decimal_calls;
    assert(v->vt==14);
    if(v->scale>28)return (int)0x80020005u;
    double x=ldexp((double)v->hi,64)+(double)v->lo;
    for(unsigned i=0;i<v->scale;i++)x/=10.;
    *out=(v->sign&128)?-x:x;return 0;
}
static uint64_t bits(double n){uint64_t u;memcpy(&u,&n,8);return u;}
static void number(Variant v,double n,unsigned scale){
    hrcom_error=0;Cell c=hrcom_from_variant(&v);
    assert(c.tag==UINT64_C(0x8000000000000005));assert(c.val==(uintptr_t)item);
    double actual;memcpy(&actual,item,8);
    assert(fabs(actual-n)<=fmax(fabs(n)*1e-14,1e-20));assert((item[1]&65535)==scale);assert(!hrcom_error);
}
int main(void){
    hrcom_api_VariantTimeToSystemTime=date_api;hrcom_api_VarR8FromCy=cy_api;hrcom_api_VarR8FromDec=dec_api;
    Variant v={.vt=7,.lo=bits(46023.5)};
    Cell c=hrcom_from_variant(&v);assert(c.tag==11&&c.val==20260101&&!hrcom_error);
    v.lo=bits(1e100);c=hrcom_from_variant(&v);assert(c.tag==1&&hrcom_error==0x80020005u);
    number((Variant){.vt=6,.lo=(uint64_t)(int64_t)-12345678},-1234.5678,4);
    number((Variant){.vt=6,.lo=0},0,4);
    number((Variant){.vt=14,.scale=3,.lo=12345},12.345,3);
    number((Variant){.vt=14,.scale=5,.sign=128,.lo=123456},-1.23456,5);
    number((Variant){.vt=14,.scale=20,.hi=1,.lo=0},ldexp(1.,64)/1e20,15);
    number((Variant){.vt=5,.lo=bits(1.5)},1.5,2);
    hrcom_error=0;c=hrcom_from_variant(&(Variant){.vt=14,.scale=29});assert(c.tag==1&&hrcom_error==0x80020005u);
    hrcom_error=0;c=hrcom_from_variant(&(Variant){.vt=1});assert(c.tag==1&&!hrcom_error);
    c=hrcom_from_variant(&(Variant){.vt=999});assert(c.tag==1&&hrcom_error==0x80020008u);
    assert(date_calls==2&&currency_calls==2&&decimal_calls==4);
    puts("COM VARIANT mock: OK (date, currency, decimal, negative, high mantissa, failures, NULL, R8)");
}
