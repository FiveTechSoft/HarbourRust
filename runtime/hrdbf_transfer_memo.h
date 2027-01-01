/* V0058: physical DBF transfer, memo companion validation and creation.
 * Keep snapshot and append semantics separate from text serialization.
 * Only existing append-only DBT/FPT text codecs; no binary memo support. */
static int hrdbf_transfer_memo_profile(const hrdbf_file*f){
 const hrdbf_area*a=&f->area;unsigned j,has=0;uint64_t next,bs;
 if(!a->open||!f->owned||!a->memo||a->memo!=f->memo_owned||
    f->memo_size<512||f->owned[14]||f->owned[15]||(f->owned[28]&~1u))return 0;
 if(f->owned[0]==0x83){
  next=(uint32_t)a->memo[0]|((uint32_t)a->memo[1]<<8)|((uint32_t)a->memo[2]<<16)|((uint32_t)a->memo[3]<<24);
  bs=512;
 }else if(f->owned[0]==0xf5){
  next=((uint32_t)a->memo[0]<<24)|((uint32_t)a->memo[1]<<16)|((uint32_t)a->memo[2]<<8)|a->memo[3];
  bs=((uint32_t)a->memo[6]<<8)|a->memo[7];
 }else return 0;
 if(!next||!bs||next*bs<f->memo_size||next*bs>HRDBF_MAX_BYTES)return 0;
 for(j=0;j<a->nfields;j++){
  const hrdbf_field*x=&a->fields[j];
  if(f->owned[32+32*j+18])return 0;
  if(x->type=='M'){
   /* No four-byte DBT or decimal FPT pointer variants. */
   if(x->width!=(f->owned[0]==0x83?10:4))return 0;
   has=1;
  }else if(x->type!='C'&&x->type!='N'&&x->type!='F'&&x->type!='D'&&x->type!='L')return 0;
 }
 if(!has)return 0;
 /* Reject invalid DBT pointers instead of allowing later append to
  * silently turn missing memo references into unrelated data. */
 for(j=0;j<a->nfields;j++)if(a->fields[j].type=='M'){
  const hrdbf_field*x=&a->fields[j];uint32_t r;
  for(r=0;r<a->count;r++){
   const unsigned char*p=a->bytes+a->header+(size_t)r*a->record+x->offset;
   uint64_t block=0;size_t off,end;unsigned i=0;
   if(x->width==4)block=(uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);
   else{while(i<10&&p[i]==' ')i++;for(;i<10;i++){if(p[i]<'0'||p[i]>'9')return 0;block=block*10+p[i]-'0';}}
   if(!block)continue;
   if(block>=next||block*bs<512||block*bs>=f->memo_size)return 0;
   off=(size_t)(block*bs);
   if(f->owned[0]==0x83){
    for(end=off;end<f->memo_size&&a->memo[end]!=26;end++);
    if(end==f->memo_size)return 0;
   }
  }
 }
 return 1;
}

/* Make the memo auxiliary first, DBF second. Never overwrite either.
 * Roll back only the newly created memo on DBF creation failure. */
static int hrdbf_transfer_copy_pair(const char*path,size_t len,const unsigned char*img,size_t size,
                                    const hrdbf_file*f,unsigned structure_only){
 char memo[HRDBF_APP_PATH_MAX];size_t i;
 unsigned char empty[512]={0};const unsigned char*aux=f->memo_owned;
 size_t m=f->memo_size;int result;
 for(i=0;i<len-4;i++)memo[i]=path[i];
 memo[i++]='.';memo[i++]=img[0]==0xf5?'f':'d';memo[i++]=img[0]==0xf5?'p':'b';memo[i++]='t';memo[i]=0;
 if(structure_only){
  /* Use canonical empty memo formats, independent of source allocator
   * state. All structure-only records are absent. */
  if(img[0]==0xf5){empty[3]=8;empty[7]=64;}
  else{empty[0]=1;empty[5]=2;}
  aux=empty;m=sizeof empty;
 }
#ifdef _WIN32
 {WCHAR wp[HRDBF_APP_PATH_MAX],wm[HRDBF_APP_PATH_MAX];
  if(!hrdbfw_path(path,wp)||!hrdbfw_path(memo,wm))return 0;
  result=hrdbfw_create_new(wm,aux,(DWORD)m);
  if(result!=1)return result;
  result=hrdbfw_create_new(wp,img,(DWORD)size);
  if(result!=1&&!DeleteFileW(wm))return -1;
 }
#else
 result=hrdbf_app_create_new(memo,aux,m);
 if(result!=1)return result;
 result=hrdbf_app_create_new(path,img,size);
 if(result!=1&&syscall3(87,(long)memo,0,0)<0)return -1;
#endif
 return result;
}
