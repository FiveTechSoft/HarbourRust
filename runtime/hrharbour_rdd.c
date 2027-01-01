/* Own MIT. OPTIONAL `--harbour-rdd` backend for hbc (Windows x64 only).
 *
 * Implements hbc's DBF seam - the SysV `hrdbf_app_*` entry points that the
 * default mode takes from runtime/hrdbf_app.c - on top of Harbour 3.2's own
 * VM + RDD (DBFCDX/DBFNTX/DBFFPT), plus the write/index entries only this
 * mode emits. Harbour is linked, not copied: GPL with the Harbour linking
 * exception (docs/HARBOUR-RDD-2026-11-16.md). hbc never references these
 * symbols unless `--harbour-rdd` is given; default builds are unchanged.
 *
 * hbc compiles this file with the MinGW gcc found at link time:
 *   gcc -c -O2 -I<harbour>/include -I<tmp> hrharbour_rdd.c   [-DHR_HB_DLL]
 * Process shape: the exe starts in the MinGW CRT (mainCRTStartup), main()
 * below registers the symbols it calls, selects the CGI GT, starts the VM
 * without a PRG main and calls hbc's own `_start`. Every hbc exit path
 * calls hr_hb_exitprocess instead of ExitProcess, so hb_vmQuit closes and
 * flushes every work area first.
 *
 * Errors raised inside Harbour (RDD, FieldPut, ...) go through a low-level
 * error handler that follows Harbour's ErrorSys defaults (zero divide -> 0,
 * lock retry, NetErr for shared open/append-lock) and otherwise formats
 * the ErrorSys message plus Harbour's own call frames, then hands it to
 * hbc's hrm_fail, which appends hbc's frames and exits 1 (headless
 * terminal profile, docs/MACRO-ERROR-CONTRACT.md: no Alert line). */
#include "hbapi.h"
#include "hbapiitm.h"
#include "hbapirdd.h"
#include "dbinfo.ch"
#include "hbapierr.h"
#include "hbapigt.h"
#include "hbvm.h"
#include "hbstack.h"
#include <windows.h>
#include <math.h>
#include <string.h>
#include <stdio.h>
#include <stdarg.h>
#include "hrdyn.h"
#include "hrvalue.h"
#include "hrdbf_ordmeta.h"
#include "hrdbf_metainfo.h"
#include "hrdbf_drivers.h"
#include "hrvalue.c"

#define HR_SYSV __attribute__((sysv_abi, force_align_arg_pointer))
typedef void *(__attribute__((sysv_abi)) *hr_copy_fn)(const void *, size_t);

/* hbc side (emitted assembly, SysV). */
extern void __attribute__((sysv_abi)) _start( void );
extern void __attribute__((sysv_abi, noreturn)) hrm_fail( const char *, size_t );

/* C-level HB_FUNCs are not dynamic symbols until a module registers them.
 * Register (and so force-link) everything called by name, the RDDs and
 * ErrorSys (hb_vmInit runs it; the error block must exist). */
HB_FUNC_EXTERN( DBFCDX ); HB_FUNC_EXTERN( DBFNTX ); HB_FUNC_EXTERN( DBFFPT );
HB_FUNC_EXTERN( DBCREATE ); HB_FUNC_EXTERN( DBUSEAREA ); HB_FUNC_EXTERN( DBCLOSEAREA ); HB_FUNC_EXTERN( DBGOTOP );
HB_FUNC_EXTERN( DBSELECTAREA ); HB_FUNC_EXTERN( SELECT ); HB_FUNC_EXTERN( ALIAS );
HB_FUNC_EXTERN( USED ); HB_FUNC_EXTERN( DBCLOSEALL );
HB_FUNC_EXTERN( DBGOBOTTOM ); HB_FUNC_EXTERN( DBGOTO ); HB_FUNC_EXTERN( DBSKIP ); HB_FUNC_EXTERN( FIELDGET );
HB_FUNC_EXTERN( FIELDPUT ); HB_FUNC_EXTERN( FIELDPOS ); HB_FUNC_EXTERN( RECNO ); HB_FUNC_EXTERN( LASTREC ); HB_FUNC_EXTERN( FCOUNT );
HB_FUNC_EXTERN( BOF ); HB_FUNC_EXTERN( EOF ); HB_FUNC_EXTERN( DELETED ); HB_FUNC_EXTERN( FOUND );
HB_FUNC_EXTERN( DBSEEK ); HB_FUNC_EXTERN( ORDLISTADD ); HB_FUNC_EXTERN( ORDLISTCLEAR );
HB_FUNC_EXTERN( DBAPPEND ); HB_FUNC_EXTERN( ORDCREATE ); HB_FUNC_EXTERN( ORDSETFOCUS ); HB_FUNC_EXTERN( DBSETORDER ); HB_FUNC_EXTERN( DBCOMMIT ); HB_FUNC_EXTERN( DBCOMMITALL );
/* std.ch PACK/ZAP expand to these Harbour VM symbols, not DBPACK/DBZAP. */
HB_FUNC_EXTERN( __DBPACK ); HB_FUNC_EXTERN( __DBZAP ); HB_FUNC_EXTERN( ORDLISTREBUILD );
HB_FUNC_EXTERN( ORDSCOPE ); HB_FUNC_EXTERN( ORDKEYCOUNT ); HB_FUNC_EXTERN( ORDKEYNO );
HB_FUNC_EXTERN( DBSTRUCT ); HB_FUNC_EXTERN( DBINFO ); HB_FUNC_EXTERN( DBFILTER ); HB_FUNC_EXTERN( RDDNAME ); HB_FUNC_EXTERN( RDDLIST ); HB_FUNC_EXTERN( RDDSETDEFAULT );
HB_FUNC_EXTERN( ORDBAGNAME ); HB_FUNC_EXTERN( ORDBAGEXT ); HB_FUNC_EXTERN( ORDCOUNT );
HB_FUNC_EXTERN( ORDKEY ); HB_FUNC_EXTERN( DBORDERINFO );
HB_FUNC_EXTERN( ORDFOR ); HB_FUNC_EXTERN( ORDISUNIQUE ); HB_FUNC_EXTERN( ORDDESCEND ); HB_FUNC_EXTERN( ORDKEYVAL );
HB_FUNC_EXTERN( DBRELATION ); HB_FUNC_EXTERN( DBRSELECT );
HB_FUNC_EXTERN( ORDKEYGOTO ); HB_FUNC_EXTERN( ORDSKIPUNIQUE ); HB_FUNC_EXTERN( ORDNAME ); HB_FUNC_EXTERN( ORDNUMBER );
HB_FUNC_EXTERN( DBRLOCK ); HB_FUNC_EXTERN( DBRUNLOCK ); HB_FUNC_EXTERN( DBRLOCKLIST );
HB_FUNC_EXTERN( RLOCK ); HB_FUNC_EXTERN( FLOCK ); HB_FUNC_EXTERN( DBUNLOCK ); HB_FUNC_EXTERN( DBUNLOCKALL );
HB_FUNC_EXTERN( DBDELETE ); HB_FUNC_EXTERN( DBRECALL ); HB_FUNC_EXTERN( ERRORSYS ); HB_FUNC_EXTERN( HB_GT_CGI_DEFAULT );

#define HR_SYM( n ) { #n, { HB_FS_PUBLIC }, { HB_FUNCNAME( n ) }, NULL }
static HB_SYMB hr_hb_symbols[] = {
   HR_SYM( DBCREATE ), HR_SYM( DBUSEAREA ), HR_SYM( DBCLOSEAREA ), HR_SYM( DBGOTOP ), HR_SYM( DBGOBOTTOM ), HR_SYM( DBGOTO ),
   HR_SYM( DBSELECTAREA ), HR_SYM( SELECT ), HR_SYM( ALIAS ), HR_SYM( USED ), HR_SYM( DBCLOSEALL ),
   HR_SYM( DBSKIP ), HR_SYM( FIELDGET ), HR_SYM( FIELDPUT ), HR_SYM( FIELDPOS ), HR_SYM( RECNO ),
   HR_SYM( LASTREC ), HR_SYM( FCOUNT ), HR_SYM( BOF ), { "EOF", { HB_FS_PUBLIC }, { HB_FUN_EOF }, NULL },
   HR_SYM( DELETED ), HR_SYM( FOUND ), HR_SYM( DBSEEK ), HR_SYM( ORDLISTADD ), HR_SYM( ORDLISTCLEAR ),
   HR_SYM( DBAPPEND ), HR_SYM( ORDCREATE ), HR_SYM( ORDSETFOCUS ), HR_SYM( DBSETORDER ), HR_SYM( DBCOMMIT ), HR_SYM( DBCOMMITALL ),
   HR_SYM( __DBPACK ), HR_SYM( __DBZAP ), HR_SYM( ORDLISTREBUILD ),
   HR_SYM( DBSTRUCT ), HR_SYM( DBINFO ), HR_SYM( DBFILTER ), HR_SYM( RDDNAME ), HR_SYM( RDDLIST ), HR_SYM( RDDSETDEFAULT ),
   HR_SYM( ORDBAGNAME ), HR_SYM( ORDBAGEXT ), HR_SYM( ORDCOUNT ), HR_SYM( ORDKEY ), HR_SYM( DBORDERINFO ),
   HR_SYM( ORDFOR ), HR_SYM( ORDISUNIQUE ), HR_SYM( ORDDESCEND ), HR_SYM( ORDKEYVAL ),
   HR_SYM( DBRELATION ), HR_SYM( DBRSELECT ),
   HR_SYM( ORDSCOPE ), HR_SYM( ORDKEYCOUNT ), HR_SYM( ORDKEYNO ), HR_SYM( ORDKEYGOTO ), HR_SYM( ORDSKIPUNIQUE ), HR_SYM( ORDNAME ), HR_SYM( ORDNUMBER ),
   HR_SYM( DBRLOCK ), HR_SYM( DBRUNLOCK ), HR_SYM( DBRLOCKLIST ),
   HR_SYM( RLOCK ), HR_SYM( FLOCK ), HR_SYM( DBUNLOCK ), HR_SYM( DBUNLOCKALL ),
   HR_SYM( DBDELETE ), HR_SYM( DBRECALL ), HR_SYM( ERRORSYS ),
   HR_SYM( DBFCDX ), HR_SYM( DBFNTX ), HR_SYM( DBFFPT ), HR_SYM( HB_GT_CGI_DEFAULT ) };

#ifndef HR_HB_DLL
/* rtl/gtsys.c names GTWIN as the Windows default GT; satisfy that reference
 * without linking the console GT (CGI is selected explicitly in main). */
HB_FUNC( HB_GT_WIN ) {}
#endif

static int hr_hb_up;

static void hr_write_err( const char * msg )
{
   DWORD w; WriteFile( GetStdHandle( STD_ERROR_HANDLE ), msg, ( DWORD ) strlen( msg ), &w, 0 );
}
/* Internal invariant failures only (never a Harbour run-time error). */
static void hr_fail( const char * msg )
{
   hr_write_err( msg );
   if( hr_hb_up ) { hr_hb_up = 0; hb_vmQuit(); }
   ExitProcess( 1 );
}

/* ---------- Harbour run-time errors ---------- */
static void hr_cat( char * b, size_t cap, size_t * n, const char * s )
{
   while( *s && *n + 1 < cap ) b[ ( *n )++ ] = *s++;
   b[ *n ] = 0;
}
static HB_ERROR_HANDLE( hr_hb_error )
{
   PHB_ITEM e = ErrorInfo->Error;
   HB_ERRCODE gen = hb_errGetGenCode( e ), os = hb_errGetOsCode( e );
   HB_USHORT fl = hb_errGetFlags( e );
   char msg[ 4096 ], num[ 32 ], name[ HB_SYMBOL_NAME_LEN + 1 ];
   size_t n = 0; int lvl; HB_USHORT line;
   const char * s;
   /* ErrorSys DefError() defaults, in its order. */
   if( gen == 5 && ( fl & EF_CANSUBSTITUTE ) ) return hb_itemPutNI( NULL, 0 );   /* EG_ZERODIV */
   if( gen == 41 && ( fl & EF_CANRETRY ) ) return hb_itemPutL( NULL, HB_TRUE );   /* EG_LOCK */
   if( ( gen == 21 && os == 32 && ( fl & EF_CANDEFAULT ) ) ||                    /* EG_OPEN */
       ( gen == 40 && ( fl & EF_CANDEFAULT ) ) )                                  /* EG_APPENDLOCK */
   {
      hb_rddSetNetErr( HB_TRUE );
      return hb_itemPutL( NULL, HB_FALSE );
   }
   /* ErrorMessage(): "Error SUB/code  description: filename|operation". */
   hr_cat( msg, sizeof msg, &n, hb_errGetSeverity( e ) > 1 ? "Error " : "Warning " );
   s = hb_errGetSubSystem( e ); hr_cat( msg, sizeof msg, &n, s ? s : "???" );
   snprintf( num, sizeof num, "/%d", ( int ) hb_errGetSubCode( e ) ); hr_cat( msg, sizeof msg, &n, num );
   s = hb_errGetDescription( e ); if( s ) { hr_cat( msg, sizeof msg, &n, "  " ); hr_cat( msg, sizeof msg, &n, s ); }
   s = hb_errGetFileName( e );
   if( s && *s ) { hr_cat( msg, sizeof msg, &n, ": " ); hr_cat( msg, sizeof msg, &n, s ); }
   else if( ( s = hb_errGetOperation( e ) ) != NULL && *s ) { hr_cat( msg, sizeof msg, &n, ": " ); hr_cat( msg, sizeof msg, &n, s ); }
   if( os ) { snprintf( num, sizeof num, " (DOS Error %d)", ( int ) os ); hr_cat( msg, sizeof msg, &n, num ); }
   /* Harbour's own frames (e.g. DBUSEAREA(0)); hbc's frames follow in hrm_fail. */
   for( lvl = 0; hb_procinfo( lvl, name, &line, NULL ) && name[ 0 ]; lvl++ )
   {
      snprintf( num, sizeof num, "(%u)  ", ( unsigned ) line );
      hr_cat( msg, sizeof msg, &n, "\r\nCalled from " ); hr_cat( msg, sizeof msg, &n, name ); hr_cat( msg, sizeof msg, &n, num );
   }
   hrm_fail( msg, n );   /* exits through hr_hb_exitprocess(1) */
}
static HB_ERROR_INFO hr_hb_errinfo = { hr_hb_error, NULL, NULL, NULL, NULL };

/* ---------- process lifetime ---------- */
int main( int argc, char * argv[] )
{
   hb_vmProcessSymbols( hr_hb_symbols, ( HB_USHORT ) HB_SIZEOFARRAY( hr_hb_symbols ), "HRHARBOUR_RDD", 0, 0 );
   hb_gtSetDefault( "CGI" );   /* the GTWIN default costs ~65 ms of startup (measured) */
   hb_cmdargInit( argc, argv );
   hb_vmInit( HB_FALSE );      /* VM, symbols, GT, ErrorSys; no PRG main */
   hb_errorHandler( &hr_hb_errinfo );
   hr_hb_up = 1;
   _start();
   return 0;
}
/* hbc's emitted code calls this (MS ABI, ecx = exit code) instead of
 * ExitProcess on every exit path. */
void hr_hb_exitprocess( UINT code )
{
   if( hr_hb_up ) { hr_hb_up = 0; hb_vmQuit(); }
   ExitProcess( code );
}

/* Every call into a Harbour function goes through here. A QUIT requested
 * inside the call (none from the handler above, but any Harbour code path
 * may request one) is honoured now, with Harbour's ERRORLEVEL. */
static PHB_ITEM hr_doC( const char * f, HB_ULONG n, ... )
{
   PHB_ITEM a[ 8 ]; HB_ULONG i; va_list v;
   PHB_DYNS s = hb_dynsymFindName( f );
   if( ! s )
   {
      char msg[ 160 ];
      snprintf( msg, sizeof msg, "hbc: harbour-rdd symbol not linked: %s\n", f );
      hr_fail( msg );
   }
   if( n > 8 ) hr_fail( "hbc: harbour-rdd argument count outside bridge limit\n" );
   va_start( v, n ); for( i = 0; i < n; i++ ) a[ i ] = va_arg( v, PHB_ITEM ); va_end( v );
   hb_vmPushDynSym( s ); hb_vmPushNil();
   for( i = 0; i < n; i++ ) hb_vmPush( a[ i ] );
   hb_vmProc( ( HB_USHORT ) n );
   if( hb_vmRequestQuery() ) { int rc; hr_hb_up = 0; rc = hb_vmQuit(); ExitProcess( ( UINT ) rc ); }
   return hb_itemNew( hb_stackReturnItem() );
}

/* ---------- Harbour item <-> hbc Dyn cell ---------- */
static hrv_cell hr_cell( PHB_ITEM p, hr_copy_fn copy )
{
   hrv_cell c = { HRV_NIL, 0 };
   if( HB_IS_STRING( p ) || HB_IS_MEMO( p ) )
   {
      c.tag = HRV_STR_OWN; c.payload = ( uint64_t ) copy( hb_itemGetCPtr( p ), hb_itemGetCLen( p ) );
      if( ! c.payload ) hr_fail( "hbc: harbour-rdd string allocation failed\n" );
   }
   else if( HB_IS_NUMERIC( p ) )
   {
      int w, d; hb_itemGetNLen( p, &w, &d );
      if( w < 1 ) w = 1;
      if( d > 0 )
      {
         /* Harbour's item width counts integer digits only; hbc's scalar
          * numeric cell (hrv_number) carries the DBF field width. */
         double v = hb_itemGetND( p ); int i;
         for( i = 0; i < d; i++ ) v *= 10.0;
         w += d + 1;
         return hrv_number( ( int64_t ) llround( v ), ( unsigned ) w, ( unsigned ) d );
      }
      return hrv_number( ( int64_t ) hb_itemGetNInt( p ), ( unsigned ) w, 0 );
   }
   else if( HB_IS_DATE( p ) )
   {
      char s[ 9 ]; uint32_t v = 0; int i; hb_itemGetDS( p, s );
      if( s[ 0 ] != ' ' ) for( i = 0; i < 8; i++ ) v = v * 10 + ( uint32_t ) ( s[ i ] - '0' );
      return hrv_date( v );
   }
   else if( HB_IS_LOGICAL( p ) ) { c.tag = HRV_LOGICAL; c.payload = hb_itemGetL( p ) ? 1 : 0; }
   else if( ! HB_IS_NIL( p ) ) hr_fail( "hbc: harbour-rdd value type outside the admitted subset (C/N/D/L/M)\n" );
   return c;
}
/* hbc cell -> new Harbour item (the caller keeps ownership of the cell). */
static PHB_ITEM hr_item( uint64_t tag, uint64_t pay )
{
   switch( tag & 255u )
   {
      case HRV_I64: case HRV_I64_LITERAL: return hb_itemPutNInt( NULL, ( HB_MAXINT ) ( int64_t ) pay );
      case HRV_NIL: return hb_itemNew( NULL );
      case HRV_LOGICAL: return hb_itemPutL( NULL, pay != 0 );
      case HRV_STR_BORROW: case HRV_STR_OWN:
         if( ! pay ) return hb_itemPutC( NULL, "" );
         return hb_itemPutCL( NULL, ( const char * ) pay, ( HB_SIZE ) ( ( const uint64_t * ) pay )[ -1 ] );
      case HRV_DOUBLE:
      {
         union { uint64_t u; double d; } v;
         v.u = ( tag & HR_DYN_FLOAT_HEAP ) ? ( ( const uint64_t * ) pay )[ 0 ] : pay;
         return hb_itemPutND( NULL, v.d );
      }
      case HRV_DATE:
      {
         char s[ 9 ];
         if( ! pay ) return hb_itemPutDS( NULL, NULL );
         snprintf( s, sizeof s, "%08u", ( unsigned ) pay );
         return hb_itemPutDS( NULL, s );
      }
      case HRV_FIELD_NUMERIC:
      {
         hrv_cell c = { tag, pay }; unsigned d = hrv_decimals( c ), i; double v = ( double ) ( int64_t ) pay;
         if( ! d ) return hb_itemPutNIntLen( NULL, ( HB_MAXINT ) ( int64_t ) pay, ( int ) hrv_width( c ) );
         for( i = 0; i < d; i++ ) v /= 10.0;
         return hb_itemPutNDLen( NULL, v, ( int ) ( hrv_width( c ) > d ? hrv_width( c ) - d - 1 : 1 ), ( int ) d );
      }
   }
   hr_fail( "hbc: harbour-rdd value type outside the admitted subset (C/N/D/L)\n" );
   return NULL;
}
static PHB_ITEM hr_str( const unsigned char * p, size_t n ) { return hb_itemPutCL( NULL, ( const char * ) p, ( HB_SIZE ) n ); }
static void hr_do0( const char * f ) { hb_itemRelease( hr_doC( f, 0 ) ); }
static uint64_t hr_bool0( const char * f ) { PHB_ITEM r = hr_doC( f, 0 ); uint64_t v = hb_itemGetL( r ) ? 1 : 0; hb_itemRelease( r ); return v; }
static uint64_t hr_num0( const char * f ) { PHB_ITEM r = hr_doC( f, 0 ); uint64_t v = ( uint64_t ) hb_itemGetNInt( r ); hb_itemRelease( r ); return v; }

/* ---------- the seam: same names and ABI as runtime/hrdbf_app.c ---------- */
/* hbc also calls close after Main and on its panic path. */
HR_SYSV void hrdbf_app_close( void ) { if( hr_hb_up ) hr_do0( "DBCLOSEAREA" ); }
HR_SYSV uint64_t hrdbf_app_driver_mode(const unsigned char*p,size_t len)
{
   int mode=hrdbf_driver_mode(p,len);
   if(mode<0)hr_fail("hbc: DBF driver must be DBFNTX or DBFCDX\n");
   return (uint64_t)mode;
}
HR_SYSV void*hrdbf_app_rdddefault(const unsigned char*p,size_t len,hr_copy_fn copy)
{
   int mode=hrdbf_driver_mode(p,len);
   PHB_ITEM d=NULL,r;void *previous;
   /* DbSetDriver and RddSetDefault share the restricted default-driver API.
    * Canonicalize supported names; invalid/empty names are no-op queries. */
   if(mode==0||mode==1)d=hb_itemPutC(NULL,mode?"DBFCDX":"DBFNTX");
   r=d?hr_doC("RDDSETDEFAULT",1,d):hr_doC("RDDSETDEFAULT",0);
   if(!HB_IS_STRING(r)){hb_itemRelease(r);if(d)hb_itemRelease(d);hr_fail("hbc: invalid Harbour default driver result\n");}
   previous=copy(hb_itemGetCPtr(r),hb_itemGetCLen(r));
   hb_itemRelease(r);if(d)hb_itemRelease(d);
   if(!previous)hr_fail("hbc: RddSetDefault allocation failed\n");
   return previous;
}
/* flags: bit0 new area, bit1 DBFCDX (else DBFNTX), bit2 shared, bit3 readonly,
 * bit4 omitted driver (NIL invokes the VM's default). */
HR_SYSV void hrdbf_app_open6( const unsigned char * p, size_t len, uint64_t flags, const unsigned char * a, size_t alen )
{
   PHB_ITEM n = hb_itemPutL( NULL, ( flags & 1 ) != 0 ), d = ( flags & 16 ) ? hb_itemNew( NULL ) : hb_itemPutC( NULL, ( flags & 2 ) ? "DBFCDX" : "DBFNTX" ), f = hr_str( p, len );
   PHB_ITEM al = alen ? hr_str( a, alen ) : hb_itemNew( NULL ), sh = hb_itemPutL( NULL, ( flags & 4 ) != 0 ), ro = hb_itemPutL( NULL, ( flags & 8 ) != 0 );
   hb_itemRelease( hr_doC( "DBUSEAREA", 6, n, d, f, al, sh, ro ) );
   hb_itemRelease( n ); hb_itemRelease( d ); hb_itemRelease( f ); hb_itemRelease( al ); hb_itemRelease( sh ); hb_itemRelease( ro );
}
HR_SYSV void hrdbf_app_top( void ) { hr_do0( "DBGOTOP" ); }
HR_SYSV void hrdbf_app_bottom( void ) { hr_do0( "DBGOBOTTOM" ); }
HR_SYSV void hrdbf_app_skip( int64_t k ) { PHB_ITEM n = hb_itemPutNInt( NULL, k ); hb_itemRelease( hr_doC( "DBSKIP", 1, n ) ); hb_itemRelease( n ); }
HR_SYSV void hrdbf_app_goto( int64_t k ) { PHB_ITEM n = hb_itemPutNInt( NULL, k ); hb_itemRelease( hr_doC( "DBGOTO", 1, n ) ); hb_itemRelease( n ); }
HR_SYSV void hrdbf_app_ordselect( int64_t k ) { PHB_ITEM n = hb_itemPutNInt( NULL, k ); hb_itemRelease( hr_doC( "DBSETORDER", 1, n ) ); hb_itemRelease( n ); }
HR_SYSV uint64_t hrdbf_app_order_add( const unsigned char * p, size_t len ) { PHB_ITEM f = hr_str( p, len ); PHB_ITEM r = hr_doC( "ORDLISTADD", 1, f ); uint64_t v = hb_itemGetL( r ); hb_itemRelease( r ); hb_itemRelease( f ); return v; }
HR_SYSV void hrdbf_app_order_clear( void ) { hr_do0( "ORDLISTCLEAR" ); }
HR_SYSV uint64_t hrdbf_app_found( void ) { return hr_bool0( "FOUND" ); }
HR_SYSV uint64_t hrdbf_app_seek( const unsigned char * p, size_t n, uint64_t soft, uint64_t last )
{
   PHB_ITEM k = hr_str( p, n ), s = hb_itemPutL( NULL, soft != 0 ), l = hb_itemPutL( NULL, last != 0 );
   PHB_ITEM r = hr_doC( "DBSEEK", 3, k, s, l ); uint64_t v = hb_itemGetL( r );
   hb_itemRelease( r ); hb_itemRelease( k ); hb_itemRelease( s ); hb_itemRelease( l ); return v;
}
HR_SYSV uint64_t hrdbf_app_seek_dyn( uint64_t tag, uint64_t pay, uint64_t soft, uint64_t last )
{
   PHB_ITEM k = hr_item( tag, pay ), s = hb_itemPutL( NULL, soft != 0 ), l = hb_itemPutL( NULL, last != 0 );
   PHB_ITEM r = hr_doC( "DBSEEK", 3, k, s, l ); uint64_t v = hb_itemGetL( r );
   hb_itemRelease( r ); hb_itemRelease( k ); hb_itemRelease( s ); hb_itemRelease( l ); return v;
}
HR_SYSV uint64_t hrdbf_app_recno( void ) { return hr_num0( "RECNO" ); }
HR_SYSV uint64_t hrdbf_app_lastrec( void ) { return hr_num0( "LASTREC" ); }
HR_SYSV uint64_t hrdbf_app_reccount( void ) { return hr_num0( "LASTREC" ); }
HR_SYSV uint64_t hrdbf_app_fcount( void ) { return hr_num0( "FCOUNT" ); }
HR_SYSV uint64_t hrdbf_app_bof( void ) { return hr_bool0( "BOF" ); }
HR_SYSV uint64_t hrdbf_app_eof( void ) { return hr_bool0( "EOF" ); }
HR_SYSV uint64_t hrdbf_app_deleted( void ) { return hr_bool0( "DELETED" ); }
HR_SYSV hrv_cell hrdbf_app_get( int64_t n, hr_copy_fn copy )
{
   PHB_ITEM i = hb_itemPutNInt( NULL, n ), r = hr_doC( "FIELDGET", 1, i ); hrv_cell c = hr_cell( r, copy );
   hb_itemRelease( r ); hb_itemRelease( i ); return c;
}
/* Same contract as runtime/hrdbf_app.c: -1 no work area, 0 no such
 * field, else the 1-based ordinal (current work area). */
HR_SYSV int64_t hrdbf_app_fieldpos( const unsigned char * name, uint64_t len )
{
   AREAP a = ( AREAP ) hb_rddGetCurrentWorkAreaPointer(); char nm[ 64 ]; HB_USHORT i;
   if( ! a ) return -1;
   if( len >= sizeof nm ) return 0;
   memcpy( nm, name, len ); nm[ len ] = 0;
   i = hb_rddFieldIndex( a, nm );
   return ( int64_t ) i;
}
/* Metadata seam: RAX/RDX carry borrowed string pointer/length or a
 * numeric value/zero. The emitter copies strings immediately. Query the
 * active driver for the DBF field description instead of guessing from
 * the current record value. The process uses one VM thread. */
typedef struct { uint64_t value, length; } hr_metadata_pair;
static unsigned char hr_metadata_text[ HB_SYMBOL_NAME_LEN + 1 ];
HR_SYSV hr_metadata_pair hrdbf_app_metadata( int64_t ordinal, unsigned operation )
{
   static const HB_USHORT kinds[] = { DBS_NAME, DBS_TYPE, DBS_LEN, DBS_DEC };
   hr_metadata_pair result = { 0, 0 };
   AREAP a = ( AREAP ) hb_rddGetCurrentWorkAreaPointer();
   PHB_ITEM item;
   if( operation > 3 ) return result;
   if( operation < 2 ) result.value = ( uint64_t ) ( uintptr_t ) hr_metadata_text;
   if( ! a || ordinal < 1 || ordinal > UINT16_MAX ||
       ( uint64_t ) ordinal > hr_num0( "FCOUNT" ) ) return result;
   item = hb_itemNew( NULL );
   if( SELF_FIELDINFO( a, ( HB_USHORT ) ordinal, kinds[ operation ], item ) == HB_SUCCESS )
   {
      if( operation < 2 && HB_IS_STRING( item ) )
      {
         size_t len = ( size_t ) hb_itemGetCLen( item );
         if( len >= sizeof hr_metadata_text )
         {
            hb_itemRelease( item );
            hr_fail( "hbc: Harbour field metadata exceeds symbol name limit\n" );
         }
         memcpy( hr_metadata_text, hb_itemGetCPtr( item ), len );
         result.length = len;
      }
      else if( operation >= 2 && HB_IS_NUMERIC( item ) )
         result.value = ( uint64_t ) hb_itemGetNInt( item );
   }
   hb_itemRelease( item );
   if( hb_vmRequestQuery() ) { int rc; hr_hb_up = 0; rc = hb_vmQuit(); ExitProcess( ( UINT ) rc ); }
   return result;
}
/* alias->: select the alias's area; 0 = no such alias (BASE/1002), else
 * the previous area number for hrdbf_app_area_restore. */
HR_SYSV int64_t hrdbf_app_alias_enter( const unsigned char * a, uint64_t alen )
{
   char nm[ 64 ]; int old = hb_rddGetCurrentWorkAreaNumber();
   if( ! alen || alen >= sizeof nm ) return 0;
   memcpy( nm, a, alen ); nm[ alen ] = 0;
   if( hb_rddSelectWorkAreaAlias( nm ) != HB_SUCCESS ) { hb_rddSelectWorkAreaNumber( old ); return 0; }
   if( ! hb_rddGetCurrentWorkAreaPointer() ) { hb_rddSelectWorkAreaNumber( old ); return 0; }
   return old > 0 ? old : 1;
}
/* Keep the former seam name available for existing generated objects. */
HR_SYSV int64_t hrdbf_app_alias_select( const unsigned char * a, uint64_t alen )
{
   return hrdbf_app_alias_enter( a, alen );
}
HR_SYSV void hrdbf_app_area_restore( int64_t old ) { hb_rddSelectWorkAreaNumber( ( int ) old ); }

/* Public workarea calls delegate to Harbour's own semantics. The lookup
 * Select(cAlias) never switches areas, unlike DBSELECTAREA(cAlias). */
HR_SYSV int64_t hrdbf_app_selected( void ) { return ( int64_t ) hr_num0( "SELECT" ); }
HR_SYSV int64_t hrdbf_app_alias_area( const unsigned char * a, size_t len )
{
   PHB_ITEM i = hr_str( a, len ), r = hr_doC( "SELECT", 1, i );
   int64_t area = ( int64_t ) hb_itemGetNInt( r );
   hb_itemRelease( r ); hb_itemRelease( i ); return area;
}
HR_SYSV void hrdbf_app_select( int64_t area )
{
   PHB_ITEM i = hb_itemPutNInt( NULL, area );
   hb_itemRelease( hr_doC( "DBSELECTAREA", 1, i ) ); hb_itemRelease( i );
}
HR_SYSV void hrdbf_app_select_alias( const unsigned char * a, size_t len )
{
   PHB_ITEM i = hr_str( a, len );
   hb_itemRelease( hr_doC( "DBSELECTAREA", 1, i ) ); hb_itemRelease( i );
}
HR_SYSV hrv_cell hrdbf_app_alias( int64_t area, hr_copy_fn copy )
{
   PHB_ITEM i = area ? hb_itemPutNInt( NULL, area ) : NULL;
   PHB_ITEM r = i ? hr_doC( "ALIAS", 1, i ) : hr_doC( "ALIAS", 0 );
   hrv_cell c = hr_cell( r, copy );
   hb_itemRelease( r ); if( i ) hb_itemRelease( i ); return c;
}
HR_SYSV uint64_t hrdbf_app_used( void ) { return hr_bool0( "USED" ); }
HR_SYSV void hrdbf_app_close_all( void ) { hr_do0( "DBCLOSEALL" ); }


/* ---------- writes and orders (emitted only under --harbour-rdd) ---------- */
HR_SYSV void hrdbf_app_append( void ) { hr_do0( "DBAPPEND" ); }
HR_SYSV void hrdbf_app_commit( void ) { hr_do0( "DBCOMMIT" ); }
HR_SYSV void hrdbf_app_commit_all( void ) { hr_do0( "DBCOMMITALL" ); }
HR_SYSV void hrdbf_app_pack( void ) { hr_do0( "__DBPACK" ); }
HR_SYSV void hrdbf_app_zap( void ) { hr_do0( "__DBZAP" ); }
HR_SYSV void hrdbf_app_reindex( void ) { hr_do0( "ORDLISTREBUILD" ); }
HR_SYSV uint64_t hrdbf_app_ordkeycount( void ) { return hr_num0( "ORDKEYCOUNT" ); }
HR_SYSV uint64_t hrdbf_app_ordkeyno( void ) { return hr_num0( "ORDKEYNO" ); }
HR_SYSV uint64_t hrdbf_app_ordkeygoto( int64_t n )
{
   PHB_ITEM i=hb_itemPutNInt(NULL,n),r=hr_doC("ORDKEYGOTO",1,i);
   uint64_t ok=hb_itemGetL(r)!=0;hb_itemRelease(r);hb_itemRelease(i);return ok;
}
HR_SYSV uint64_t hrdbf_app_ordskipunique(int64_t direction)
{
   PHB_ITEM i,r; uint64_t ok;
   if(!direction)return 0;
   i=hb_itemPutNInt(NULL,direction>0?1:-1);r=hr_doC("ORDSKIPUNIQUE",1,i);
   ok=hb_itemGetL(r)!=0;hb_itemRelease(r);hb_itemRelease(i);return ok;
}
HR_SYSV uint64_t hrdbf_app_ordnumber( const unsigned char*p, size_t len )
{
   PHB_ITEM i=len?hr_str(p,len):NULL,r=i?hr_doC("ORDNUMBER",1,i):hr_doC("ORDNUMBER",0);
   uint64_t n=(uint64_t)hb_itemGetNInt(r);hb_itemRelease(r);if(i)hb_itemRelease(i);return n;
}
HR_SYSV hrv_cell hrdbf_app_ordname( int64_t n,hr_copy_fn copy )
{
   PHB_ITEM i=n?hb_itemPutNInt(NULL,n):NULL,r=i?hr_doC("ORDNAME",1,i):hr_doC("ORDNAME",0);
   hrv_cell c=hr_cell(r,copy);hb_itemRelease(r);if(i)hb_itemRelease(i);
   if(c.tag!=HRV_STR_OWN){c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy("",0);if(!c.payload)hr_fail("hbc: OrdName allocation failed\n");}
   return c;
}
HR_SYSV hrv_cell hrdbf_app_ordmeta( int64_t op,uint64_t tag,uint64_t pay,hr_copy_fn copy )
{
   PHB_ITEM i=NULL,r=NULL;
   hrv_cell c;
   if(op>=0&&!hrord_query(op))hr_fail("hbc: DbOrderInfo unsupported read-only selector\n");
   switch(op){
   case HRORD_BAGNAME:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDBAGNAME",1,i):hr_doC("ORDBAGNAME",0);break;
   case HRORD_BAGEXT:r=hr_doC("ORDBAGEXT",0);break;
   case HRORD_COUNT:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDCOUNT",1,i):hr_doC("ORDCOUNT",0);break;
   case HRORD_KEY:case HRORD_INDEXKEY:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDKEY",1,i):hr_doC("ORDKEY",0);break;
   case HRORD_FOR:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDFOR",1,i):hr_doC("ORDFOR",0);break;
   case HRORD_UNIQUE:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDISUNIQUE",1,i):hr_doC("ORDISUNIQUE",0);break;
   case HRORD_DESCEND:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDDESCEND",1,i):hr_doC("ORDDESCEND",0);break;
   case HRORD_KEYCOUNT:case HRORD_KEYNO:
      if((tag&255u)!=HRV_NIL){
         switch(tag&255u){
         case HRV_I64:case HRV_I64_LITERAL:case HRV_STR_BORROW:case HRV_STR_OWN:break;
         default:hr_fail("hbc: order selector must be integer or string\n");
         }
         /* NIL and explicit zero use the controlling (or natural) order. */
         if(!((tag&255u)==HRV_I64||(tag&255u)==HRV_I64_LITERAL)||pay)i=hr_item(tag,pay);
      }
      if(op==HRORD_KEYCOUNT)r=i?hr_doC("ORDKEYCOUNT",1,i):hr_doC("ORDKEYCOUNT",0);
      else r=i?hr_doC("ORDKEYNO",1,i):hr_doC("ORDKEYNO",0);
      break;
   case HRORD_KEYVAL:
      if((tag&255u)!=HRV_NIL)i=hr_item(tag,pay);
      r=i?hr_doC("ORDKEYVAL",1,i):hr_doC("ORDKEYVAL",0);break;
   default:
      if(op<0)hr_fail("hbc: invalid order metadata operation\n");
      i=hb_itemPutNInt(NULL,op);r=hr_doC("DBORDERINFO",1,i);break;
   }
   if(op==HRORD_COUNT||op==HRORD_KEYCOUNT||op==HRORD_KEYNO){c.tag=HRV_I64;c.payload=(uint64_t)hb_itemGetNInt(r);}
   else if(op==HRORD_UNIQUE||op==HRORD_DESCEND){c.tag=HRV_LOGICAL;c.payload=(uint64_t)(hb_itemGetL(r)!=0);}
   else c=hr_cell(r,copy);
   hb_itemRelease(r);if(i)hb_itemRelease(i);
   if((op==HRORD_BAGNAME||op==HRORD_BAGEXT||op==HRORD_INDEXKEY||op==HRORD_KEY||op==HRORD_FOR)&&c.tag!=HRV_STR_OWN){
      c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy("",0);
      if(!c.payload)hr_fail("hbc: order metadata allocation failed\n");
   }
   return c;
}
HR_SYSV uint64_t*hrdbf_app_dbstruct(hrmeta_alloc alloc,hrmeta_copy copy)
{
   PHB_ITEM r=hr_doC("DBSTRUCT",0);HB_SIZE n=hb_arrayLen(r),j;
   uint64_t*rows;
   if(!HB_IS_ARRAY(r)||n>2046){hb_itemRelease(r);hr_fail("hbc: invalid Harbour DbStruct result\n");}
   rows=hrmeta_array(alloc,n);
   if(!rows){hb_itemRelease(r);hr_fail("hbc: DbStruct allocation failed\n");}
   for(j=1;j<=n;j++){
      PHB_ITEM row=hb_arrayGetItemPtr(r,j),name,type;
      if(!row||!HB_IS_ARRAY(row)||hb_arrayLen(row)!=4){hb_itemRelease(r);hr_fail("hbc: invalid Harbour DbStruct row\n");}
      name=hb_arrayGetItemPtr(row,1);type=hb_arrayGetItemPtr(row,2);
      if(!name||!type||!HB_IS_STRING(name)||!HB_IS_STRING(type)||
         !hrmeta_row(rows+2*(j-1),alloc,copy,hb_itemGetCPtr(name),hb_itemGetCLen(name),
            hb_itemGetCPtr(type),hb_itemGetCLen(type),hb_arrayGetNInt(row,3),hb_arrayGetNInt(row,4))){
         hb_itemRelease(r);hr_fail("hbc: invalid Harbour DbStruct field or allocation failed\n");
      }
   }
   hb_itemRelease(r);return rows;
}
HR_SYSV uint64_t*hrdbf_app_rddlist(int64_t type,hrmeta_alloc alloc,hrmeta_copy copy)
{
   PHB_ITEM i=NULL,r;HB_SIZE n,j;uint64_t*p;
   if(type < -1||type>2)hr_fail("hbc: RddList expects RDT_FULL or RDT_TRANSFER\n");
   if(type>=0)i=hb_itemPutNInt(NULL,type);
   r=i?hr_doC("RDDLIST",1,i):hr_doC("RDDLIST",0);
   if(i)hb_itemRelease(i);
   n=hb_arrayLen(r);p=HB_IS_ARRAY(r)?hrmeta_array(alloc,n):NULL;
   if(!p){hb_itemRelease(r);hr_fail("hbc: invalid Harbour RddList result\n");}
   for(j=1;j<=n;j++){
      PHB_ITEM v=hb_arrayGetItemPtr(r,j);
      if(!v||!HB_IS_STRING(v)||!hrmeta_string(p+2*(j-1),2,copy,hb_itemGetCPtr(v),hb_itemGetCLen(v))){
         hb_itemRelease(r);hr_fail("hbc: invalid Harbour RddList element or allocation failed\n");
      }
   }
   hb_itemRelease(r);return p;
}
HR_SYSV hrv_cell hrdbf_app_dbinfo(int64_t op,hr_copy_fn copy)
{
   PHB_ITEM i=NULL,r;hrv_cell c;
   if(op==-1)r=hr_doC("DBFILTER",0);
   else if(op==-2)r=hr_doC("RDDNAME",0);
   else{
      if(!hrmeta_query(op))hr_fail("hbc: DbInfo unsupported read-only selector\n");
      i=hb_itemPutNInt(NULL,op);r=hr_doC("DBINFO",1,i);
   }
   c=hr_cell(r,copy);hb_itemRelease(r);if(i)hb_itemRelease(i);
   if(op<0&&c.tag!=HRV_STR_OWN){
      c.tag=HRV_STR_OWN;c.payload=(uint64_t)copy("",0);
      if(!c.payload)hr_fail("hbc: DBF metadata allocation failed\n");
   }
   return c;
}
HR_SYSV hrv_cell hrdbf_app_relmeta(int64_t op,int64_t ordinal,hr_copy_fn copy)
{
   PHB_ITEM i,r;hrv_cell c;
   if(op!=0&&op!=1)hr_fail("hbc: invalid relation metadata operation\n");
   /* Avoid narrowing out-of-range ordinals in Harbour's relation API. */
   if(ordinal<=0||ordinal>65535){
      if(op==1)return (hrv_cell){HRV_I64,0};
      c=(hrv_cell){HRV_STR_OWN,(uint64_t)copy("",0)};
      if(!c.payload)hr_fail("hbc: relation metadata allocation failed\n");
      return c;
   }
   i=hb_itemPutNInt(NULL,ordinal);
   if(op==1){r=hr_doC("DBRSELECT",1,i);c=(hrv_cell){HRV_I64,(uint64_t)hb_itemGetNInt(r)};}
   else{r=hr_doC("DBRELATION",1,i);c=hr_cell(r,copy);}
   hb_itemRelease(r);hb_itemRelease(i);
   if(op==0&&c.tag!=HRV_STR_OWN){
      c=(hrv_cell){HRV_STR_OWN,(uint64_t)copy("",0)};
      if(!c.payload)hr_fail("hbc: relation metadata allocation failed\n");
   }
   return c;
}
HR_SYSV hrv_cell hrdbf_app_ordscope( int64_t which,uint64_t set,uint64_t tag,uint64_t pay,hr_copy_fn copy )
{
   PHB_ITEM i,v,r;
   if(which<0||which>2||set>1||(which==2&&!set))
      hr_fail("hbc: OrdScope expects 0 (top), 1 (bottom), or 2 with bound/NIL (both)\n");
   i=hb_itemPutNInt(NULL,which);v=set?hr_item(tag,pay):NULL;
   r=v?hr_doC("ORDSCOPE",2,i,v):hr_doC("ORDSCOPE",1,i);
   hrv_cell c=hr_cell(r,copy);hb_itemRelease(r);if(v)hb_itemRelease(v);hb_itemRelease(i);return c;
}

HR_SYSV void hrdbf_app_delete( void ) { hr_do0( "DBDELETE" ); }
HR_SYSV void hrdbf_app_recall( void ) { hr_do0( "DBRECALL" ); }
/* FieldPut( n, value ): the Harbour function (its frame shows in errors). */
HR_SYSV void hrdbf_app_fieldput( int64_t n, uint64_t tag, uint64_t pay )
{
   PHB_ITEM i = hb_itemPutNInt( NULL, n ), v = hr_item( tag, pay );
   hb_itemRelease( hr_doC( "FIELDPUT", 2, i, v ) ); hb_itemRelease( i ); hb_itemRelease( v );
}
/* NAME := value / ALIAS->NAME := value: the VM's direct field store (no
 * function frame, like Harbour's POPFIELD/POPALIASEDFIELD). */
HR_SYSV void hrdbf_app_put( int64_t n, uint64_t tag, uint64_t pay )
{
   AREAP a = ( AREAP ) hb_rddGetCurrentWorkAreaPointer(); PHB_ITEM v = hr_item( tag, pay );
   if( a ) SELF_PUTVALUE( a, ( HB_USHORT ) n, v );
   hb_itemRelease( v );
   if( hb_vmRequestQuery() ) { int rc; hr_hb_up = 0; rc = hb_vmQuit(); ExitProcess( ( UINT ) rc ); }
}
/* ordCreate( cBag, cTag, cKey ): no block, the RDD macro-compiles cKey. */
HR_SYSV void hrdbf_app_ordcreate( const unsigned char * b, size_t bl, const unsigned char * t, size_t tl, const unsigned char * k, size_t kl )
{
   PHB_ITEM pb = bl ? hr_str( b, bl ) : hb_itemNew( NULL ), pt = tl ? hr_str( t, tl ) : hb_itemNew( NULL ), pk = hr_str( k, kl );
   hb_itemRelease( hr_doC( "ORDCREATE", 3, pb, pt, pk ) );
   hb_itemRelease( pb ); hb_itemRelease( pt ); hb_itemRelease( pk );
}
/* B01: transfer the validated, bounded DArr2 descriptors as Harbour items.
 * The native header is only a descriptor carrier; Harbour writes the file.
 * No raw hbc arrays/pointers are passed to Harbour's VM. */
HR_SYSV void hrdbf_app_create_rows_rdd_mode( const unsigned char * path, size_t plen,
                                    const unsigned char * image, size_t size, uint64_t mode )
{
   size_t i, n, j; PHB_ITEM file, rows, row, item, result;
   if( !path || !plen || plen > 258 || memchr( path, 0, plen ) ||
       path[ plen - 1 ] == '/' || path[ plen - 1 ] == '\\' ||
       !image || size < 67 || size > 3235 || ( size - 35 ) % 32 ||
       ( image[ 0 ] != 3 && image[ 0 ] != 0x83 && image[ 0 ] != 0xf5 ) || mode > 2 )
      hr_fail( "dbCreate failed (external RDD requires validated field rows and a valid path)\n" );
   n = ( size - 35 ) / 32;
   file = hr_str( path, plen );
   rows = hb_itemArrayNew( ( HB_SIZE ) n );
   for( i = 0; i < n; i++ )
   {
      const unsigned char * f = image + 32 + 32 * i;
      for( j = 0; j < 10 && f[ j ]; j++ ) {}
      row = hb_itemArrayNew( 4 );
      item = hr_str( f, j ); hb_arraySet( row, 1, item ); hb_itemRelease( item );
      item = hr_str( f + 11, 1 ); hb_arraySet( row, 2, item ); hb_itemRelease( item );
      item = hb_itemPutNI( NULL, f[ 16 ] ); hb_arraySet( row, 3, item ); hb_itemRelease( item );
      item = hb_itemPutNI( NULL, f[ 17 ] ); hb_arraySet( row, 4, item ); hb_itemRelease( item );
      hb_arraySet( rows, ( HB_SIZE ) i + 1, row ); hb_itemRelease( row );
   }
   if( mode || image[ 0 ] != 3 )
   {
      const char * name = ( mode == 1 || image[ 0 ] == 0xf5 ) ? "DBFCDX" : "DBFNTX";
      PHB_ITEM driver = hr_str( ( const unsigned char * ) name, 6 );
      result = hr_doC( "DBCREATE", 3, file, rows, driver );
      hb_itemRelease( driver );
   }
   else
      result = hr_doC( "DBCREATE", 2, file, rows );
   hb_itemRelease( result ); hb_itemRelease( file ); hb_itemRelease( rows );
}
HR_SYSV void hrdbf_app_create_rows_rdd( const unsigned char * path, size_t plen,
                                    const unsigned char * image, size_t size )
{
   hrdbf_app_create_rows_rdd_mode( path, plen, image, size, 0 );
}
HR_SYSV void hrdbf_app_create_rows_fail( const char * msg )
{
   hr_fail( msg );
}
/* dbCreateIndex(cFile,cKey): single order, RDD compiles the key expression. */
HR_SYSV void hrdbf_app_createindex( const unsigned char * b, size_t bl, const unsigned char * k, size_t kl )
{
   hrdbf_app_ordcreate( b, bl, NULL, 0, k, kl );
}
/* ordSetFocus( cTag ) -> previous order name. */
HR_SYSV hrv_cell hrdbf_app_ordsetfocus( const unsigned char * t, size_t tl, hr_copy_fn copy )
{
   PHB_ITEM pt = hr_str( t, tl ), r = hr_doC( "ORDSETFOCUS", 1, pt ); hrv_cell c = hr_cell( r, copy );
   hb_itemRelease( r ); hb_itemRelease( pt ); return c;
}

/* ---------- pure scalar helpers: identical to runtime/hrdbf_app.c ---------- */
HR_SYSV size_t hrdbf_app_render( uint64_t tag, uint64_t pay, unsigned char * out )
{
   hrv_cell c = { tag, pay }; size_t n = 0;
   if( hrv_render( c, out, 256, &n ) ) hr_fail( "hbc: DBF scalar render rejected\n" );
   return n;
}
HR_SYSV int64_t hrdbf_app_integer( uint64_t tag, uint64_t pay )
{
   hrv_cell c = { tag, pay }; int64_t n; hrv_error e = hrv_i64( c, &n );
   if( e == HRV_DECIMAL_I64 ) hr_fail( "hbc: DBF decimal numeric cannot enter I64 operation\n" );
   if( e ) hr_fail( "hbc: DBF scalar cannot enter I64 operation\n" );
   return n;
}
HR_SYSV uint64_t hrdbf_app_equal( uint64_t ta, uint64_t pa, uint64_t tb, uint64_t pb )
{
   hrv_cell a = { ta, pa }, b = { tb, pb }; int yes;
   if( hrv_equal( a, b, &yes ) ) hr_fail( "hbc: DBF scalar comparison is outside this increment\n" );
   return ( uint64_t ) yes;
}
/* D4: ordering comparisons widen numerics by value (hrv_compare) -
 * identical semantics to the native adapter. */
HR_SYSV int64_t hrdbf_app_compare( uint64_t ta, uint64_t pa, uint64_t tb, uint64_t pb )
{
   hrv_cell a = { ta, pa }, b = { tb, pb }; int64_t r; hrv_error e;
   if( hrv_kind( a ) == HRV_DATE && hrv_kind( b ) == HRV_DATE ) return pa < pb ? -1 : pa > pb;
   e = hrv_compare( a, b, &r ); if( e ) hr_fail( "hbc: DBF scalar comparison is outside this increment\n" );
   return r;
}
HR_SYSV uint64_t hrdbf_app_empty( uint64_t t, uint64_t p )
{
   hrv_cell c = { t, p }; unsigned k = hrv_kind( c ); int yes;
   if( k == HRV_STR_OWN || k == HRV_STR_BORROW )
   {
      size_t i, n = ( ( const uint64_t * ) p )[ -1 ]; const unsigned char * s = ( const unsigned char * ) p;
      for( i = 0; i < n; i++ ) if( s[ i ] != ' ' && s[ i ] != 9 && s[ i ] != 10 && s[ i ] != 13 ) return 0;
      return 1;
   }
   if( k == HRV_ARRAY ) return ! p || ! ( ( const uint64_t * ) p )[ -1 ];
   if( k == HRV_DOUBLE ) { union { uint64_t u; double d; } v; v.u = ( t & HR_DYN_FLOAT_HEAP ) ? ( ( const uint64_t * ) p )[ 0 ] : p; return v.d == 0.0; }
   if( k == HRV_BLOCK ) return 0;
   if( hrv_empty( c, &yes ) ) hr_fail( "hbc: DBF scalar Empty rejected\n" );
   return ( uint64_t ) yes;
}
/* D3: Dyn numeric arithmetic entry point - identical semantics to the
 * native adapter (shared hrv_arith), so both adapters agree cell for cell. */
HR_SYSV hrv_cell hrdbf_app_arith( uint64_t op, uint64_t ta, uint64_t pa, uint64_t tb, uint64_t pb )
{
   hrv_cell a = { ta, pa }, b = { tb, pb }, r; hrv_error e = hrv_arith( ( unsigned ) op, a, b, &r );
   if( e == HRV_ZERODIV ) hr_fail( "hbc: DBF arithmetic division by zero\n" );
   if( e == HRV_TYPE ) hr_fail( "hbc: DBF arithmetic on a NIL or non-numeric operand\n" );
   if( e ) hr_fail( "hbc: DBF arithmetic rejected\n" );
   return r;
}
HR_SYSV void hrdbf_app_unsupported( void ) { hr_fail( "hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n" ); }

HR_SYSV uint64_t hrdbf_app_refresh(void){if(!hrdbf_app_used())return 0;hrdbf_app_skip(0);return 1;}
HR_SYSV uint64_t hrdbf_app_rlock(void){return hr_bool0("RLOCK");}
HR_SYSV uint64_t hrdbf_app_rlock_at(int64_t rec){
 PHB_ITEM i=hb_itemPutNInt(NULL,rec),r=hr_doC("DBRLOCK",1,i);
 uint64_t ok=hb_itemGetL(r)?1:0;hb_itemRelease(r);hb_itemRelease(i);return ok;
}
HR_SYSV void hrdbf_app_runlock_at(int64_t rec){
 PHB_ITEM i=hb_itemPutNInt(NULL,rec);hb_itemRelease(hr_doC("DBRUNLOCK",1,i));hb_itemRelease(i);
}
typedef void*(__attribute__((sysv_abi)) *hrdbf_array_alloc)(size_t);
HR_SYSV uint64_t*hrdbf_app_rlock_list(hrdbf_array_alloc alloc){
 PHB_ITEM r=hr_doC("DBRLOCKLIST",0);HB_SIZE n=hb_arrayLen(r),i;
 uint64_t*p;
 if(!HB_IS_ARRAY(r)||n>(SIZE_MAX-8)/16){hb_itemRelease(r);hr_fail("hbc: invalid Harbour record lock list\n");}
 p=alloc(8+(size_t)n*16);
 if(!p){hb_itemRelease(r);hr_fail("hbc: DBF lock list allocation failed\n");}
 p[0]=n;
 for(i=0;i<n;i++){p[1+2*i]=9;p[2+2*i]=(uint64_t)hb_arrayGetNInt(r,i+1);}
 hb_itemRelease(r);return p+1;
}
HR_SYSV uint64_t hrdbf_app_flock(void){return hr_bool0("FLOCK");}
HR_SYSV void hrdbf_app_unlock(void){hr_do0("DBUNLOCK");}
HR_SYSV void hrdbf_app_unlock_all(void){hr_do0("DBUNLOCKALL");}
