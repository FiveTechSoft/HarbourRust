/* Included by both file adapters after hrntx_file is declared. */
static unsigned hrntx_file_tags(const hrntx_file*f){return f->cdx?f->tag_count:1;}
static void hrntx_file_tag_select(hrntx_file*f,unsigned tag){
 if(f->cdx&&f->tag_count>1){hrntx_index_move(&f->index,&f->views[tag]);f->tag_slot=tag;}
}
static hrntx_error hrntx_file_read_cdx(hrntx_file*f,const hrdbf_area*d){
 size_t cap=(size_t)d->count*sizeof(hrntx_entry),np=(f->size/512+7)/8,nr=((size_t)d->count+7)/8;unsigned j;hrcdx_tag tags[HRCDX_MAX_TAGS];size_t at=cap*f->tag_count;
 if(hrcdx_directory(f->bytes,f->size,tags)!=f->tag_count)return HRNTX_FORMAT;
 for(j=0;j<f->tag_count;j++){
  size_t extra=(size_t)d->count*cx16(f->bytes+tags[j].header+12);
  hrntx_error e=hrcdx_open_tag(&f->views[j],f->bytes,f->size,d,
    (hrntx_entry*)(f->work+cap*j),d->count,f->work+at,np+nr+extra,j);
  at+=np+nr+extra;
  if(e)return e;
 }
 hrntx_index_move(&f->index,&f->views[f->tag_slot]);return HRNTX_OK;
}
static void hrntx_cdx_release(void*p,size_t n){
#ifdef _WIN32
 (void)n;hrdbfw_release(p);
#else
 syscall3(11,(long)p,n,0);
#endif
}
/* Change only navigation order. NTX ties retain ascending recno order. */
static void hrntx_reverse_view(hrntx_index*x,int cdx){
 uint32_t i,j,k;
 for(i=0;i<x->count/2;i++){hrntx_entry t=x->entries[i];x->entries[i]=x->entries[x->count-1-i];x->entries[x->count-1-i]=t;}
 if(!cdx)for(i=0;i<x->count;i=j){
  for(j=i+1;j<x->count&&!nxcmp(x->bytes+x->entries[i].key_offset,x->bytes+x->entries[j].key_offset,x->width);j++);
  for(k=0;k<(j-i)/2;k++){hrntx_entry t=x->entries[i+k];x->entries[i+k]=x->entries[j-1-k];x->entries[j-1-k]=t;}
 }
 x->desc=!x->desc;x->direction_override=!x->direction_override;
}
/* Build a complete prospective bag, validate every order before replacing
 * the owned in-memory image. Existing file is kept until normal flush. */
static hrdbf_error hrntx_file_cdx_replace(hrntx_file*f,const hrdbf_area*d,const hrcdx_tag*tags,const hrntx_index*shapes,unsigned n,unsigned selected){
 size_t cap=1536+1024*n,sortbytes=(16+240)*((size_t)d->count+1),i,j,got,worksize;
 unsigned char *temp,*sort,*img,*work;hrntx_file fresh={0};
 for(i=0;i<n;i++){size_t tree=hrcdx_tree_capacity(d->count,shapes[i].width);if(!tree||cap>HRNTX_MAX_BYTES-tree)return HRDBF_LIMIT;cap+=tree;}
 if(cap>HRNTX_MAX_BYTES||sortbytes>HRNTX_MAX_BYTES)return HRDBF_LIMIT;
 temp=allocate(cap);if(!temp)return HRDBF_MEMORY;
 sort=allocate(sortbytes);if(!sort){hrntx_cdx_release(temp,cap);return HRDBF_MEMORY;}
 got=hrcdx_bag_build(temp,cap,d,tags,shapes,n,cx16(f->bytes+16)==0,sort,sortbytes);
 hrntx_cdx_release(sort,sortbytes);
 if(!got){hrntx_cdx_release(temp,cap);return HRDBF_LIMIT;}
 img=allocate(got);if(!img){hrntx_cdx_release(temp,cap);return HRDBF_MEMORY;}
 for(i=0;i<got;i++)img[i]=temp[i];hrntx_cdx_release(temp,cap);
 worksize=(size_t)d->count*sizeof(hrntx_entry)*n+n*((got/512+7)/8+((size_t)d->count+7)/8)+hrcdx_key_space(img,got,n,d->count);
 if(worksize>HRNTX_MAX_BYTES){hrntx_cdx_release(img,got);return HRDBF_LIMIT;}
 work=allocate(worksize);if(!work){hrntx_cdx_release(img,got);return HRDBF_MEMORY;}
 fresh.bytes=img;fresh.size=got;fresh.work=work;fresh.work_size=worksize;fresh.tag_count=n;fresh.tag_slot=selected;
 if(hrntx_file_read_cdx(&fresh,d)){hrntx_cdx_release(img,got);hrntx_cdx_release(work,worksize);return HRDBF_FORMAT;}
 for(j=0;j<n;j++)if(shapes[j].direction_override)hrntx_reverse_view(&fresh.views[j],1);
 hrntx_index_move(&fresh.index,&fresh.views[selected]);
#ifdef _WIN32
 if(f->handle){CloseHandle(f->handle);f->handle=0;}
#endif
 if(f->bytes)hrntx_cdx_release(f->bytes,f->size);
 if(f->work)hrntx_cdx_release(f->work,f->work_size);
 f->bytes=img;f->size=got;f->work=work;f->work_size=worksize;
 f->tag_count=n;f->tag_slot=selected;f->dirty=1;
 for(j=0;j<n;j++)hrntx_index_move(&f->views[j],&fresh.views[j]);
 hrntx_index_move(&f->index,&fresh.index);return HRDBF_OK;
}
static hrdbf_error hrntx_file_cdx_rebuild_multi(hrntx_file*f,const hrdbf_area*d){
 hrcdx_tag tags[HRCDX_MAX_TAGS];unsigned n=hrcdx_directory(f->bytes,f->size,tags);
 if(n!=f->tag_count)return HRDBF_FORMAT;
 return hrntx_file_cdx_replace(f,d,tags,n==1?&f->index:f->views,n,f->tag_slot);
}
static hrdbf_error hrntx_file_cdx_add_tag(hrntx_file*f,const hrdbf_area*d,const unsigned char*tag,size_t tl,const hrntx_index*shape){
 hrcdx_tag tags[HRCDX_MAX_TAGS];hrntx_index shapes[HRCDX_MAX_TAGS];unsigned n,i,j,pos;unsigned char name[10];
 n=hrcdx_directory(f->bytes,f->size,tags);
 if(!n||n>=HRCDX_MAX_TAGS||!tl||tl>10||shape->field>=d->nfields)return HRDBF_LIMIT;
 for(i=0;i<10;i++)name[i]=i<tl?cxupper(tag[i]):' ';
 for(pos=0;pos<n;pos++){int c=cxcmp(tags[pos].name,name,10);if(!c)return HRDBF_FORMAT;if(c>0)break;}
 for(i=0;i<n;i++)hrntx_index_move(&shapes[i],n==1?&f->index:&f->views[i]);
 for(i=n;i>pos;i--){for(j=0;j<10;j++)tags[i].name[j]=tags[i-1].name[j];hrntx_index_move(&shapes[i],&shapes[i-1]);}
 for(j=0;j<10;j++)tags[pos].name[j]=name[j];
 hrntx_index_move(&shapes[pos],shape);
 return hrntx_file_cdx_replace(f,d,tags,shapes,n+1,pos);
}

/* Explicit replacement never discards a custom membership list. */
static hrdbf_error hrntx_file_cdx_replace_tag(hrntx_file*f,const hrdbf_area*d,const unsigned char*tag,size_t tl,const hrntx_index*shape){
 hrcdx_tag tags[HRCDX_MAX_TAGS];hrntx_index shapes[HRCDX_MAX_TAGS];
 unsigned n=hrcdx_directory(f->bytes,f->size,tags),i,pos;unsigned char name[10];
 if(!n||n!=f->tag_count||!tl||tl>10||shape->custom)return HRDBF_FORMAT;
 for(i=0;i<10;i++)name[i]=i<tl?cxupper(tag[i]):' ';
 for(pos=0;pos<n&&cxcmp(tags[pos].name,name,10);pos++);
 if(pos==n)return HRDBF_FORMAT;
 for(i=0;i<n;i++)hrntx_index_move(&shapes[i],n==1?&f->index:&f->views[i]);
 if(shapes[pos].custom)return HRDBF_FORMAT;
 hrntx_index_move(&shapes[pos],shape);
 return hrntx_file_cdx_replace(f,d,tags,shapes,n,pos);
}
/* Remove only a non-final tag. The existing builder validates every retained
 * order before adopting the proposed image; the source bag is not changed
 * by an invalid selector or failed allocation. */
static hrdbf_error hrntx_file_cdx_remove_tag(hrntx_file*f,const hrdbf_area*d,unsigned remove){
 hrcdx_tag tags[HRCDX_MAX_TAGS];hrntx_index shapes[HRCDX_MAX_TAGS];
 unsigned n=hrcdx_directory(f->bytes,f->size,tags),i,j=0,selected;
 if(n!=f->tag_count||n<2||remove>=n)return HRDBF_FORMAT;
 selected=f->tag_slot==remove?0:f->tag_slot-(f->tag_slot>remove);
 for(i=0;i<n;i++)if(i!=remove){
  if(j!=i)for(unsigned k=0;k<10;k++)tags[j].name[k]=tags[i].name[k];
  hrntx_index_move(&shapes[j],&f->views[i]);j++;
 }
 return hrntx_file_cdx_replace(f,d,tags,shapes,n-1,selected);
}

static int hrntx_file_has_custom(const hrntx_file*f){
 unsigned i;if(!f->cdx)return 0;
 if(f->tag_count==1)return f->index.custom!=0;
 for(i=0;i<f->tag_count;i++)if(f->views[i].custom)return 1;
 return 0;
}
/* Membership edits preserve all other orders and never mutate original
 * entries before successful build and validation. */
static int hrntx_file_cdx_membership(hrntx_file*f,const hrdbf_area*d,unsigned slot,uint32_t rec,int add){
 hrcdx_tag tags[HRCDX_MAX_TAGS];hrntx_index shapes[HRCDX_MAX_TAGS],*x;
 unsigned n=hrcdx_directory(f->bytes,f->size,tags),i,j,hit=0;
 size_t bytes;hrntx_entry*entries;hrdbf_error e;
 if(!n||n!=f->tag_count||slot>=n||!rec||rec>d->count)return 0;
 for(i=0;i<n;i++)hrntx_index_move(&shapes[i],n==1?&f->index:&f->views[i]);
 x=&shapes[slot];if(!x->custom)return 0;
 for(i=0;i<x->count;i++)if(x->entries[i].recno==rec)hit=1;
 if((add&&hit)||(!add&&!hit))return 0;
 bytes=((size_t)x->count+1)*sizeof(hrntx_entry);
 if(bytes>HRNTX_MAX_BYTES)return 0;
 entries=(hrntx_entry*)allocate(bytes);if(!entries)return 0;
 for(i=0,j=0;i<x->count;i++)if(x->entries[i].recno!=rec){entries[j].recno=x->entries[i].recno;entries[j++].key_offset=0;}
 if(add){entries[j].recno=rec;entries[j++].key_offset=0;}
 x->entries=entries;x->count=j;
 e=hrntx_file_cdx_replace(f,d,tags,shapes,n,f->tag_slot);
 hrntx_cdx_release(entries,bytes);return e==HRDBF_OK;
}
