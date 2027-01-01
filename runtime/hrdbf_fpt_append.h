/* B03C2: append-only FPT text blocks, big-endian header. */
static void fpt_be32(unsigned char *p,uint32_t n){unsigned i;for(i=0;i<4;i++){p[3-i]=(unsigned char)n;n>>=8;}}
static hrdbf_error fpt_plan(const unsigned char *p,size_t size,size_t len,uint32_t *next,uint32_t *nn,size_t *off,size_t *end){
 size_t bs,blocks;
 if(size<512)return HRDBF_FORMAT;
 bs=((size_t)p[6]<<8)|p[7];
 *next=((uint32_t)p[0]<<24)|((uint32_t)p[1]<<16)|((uint32_t)p[2]<<8)|p[3];
 if(!bs||!*next||*next>HRDBF_MAX_BYTES/bs)return HRDBF_FORMAT;
 *off=(size_t)*next*bs;
 if(*off<size||*off<512)return HRDBF_FORMAT;
 if(len>HRDBF_MAX_BYTES-8)return HRDBF_LIMIT;
 blocks=(len+8+bs-1)/bs;
 if(blocks>(HRDBF_MAX_BYTES-*off)/bs)return HRDBF_LIMIT;
 *end=*off+blocks*bs;*nn=*next+(uint32_t)blocks;return HRDBF_OK;
}
static void fpt_fill(unsigned char *p,size_t off,size_t len,const unsigned char *val,uint32_t nn){
 size_t i;fpt_be32(p,nn);fpt_be32(p+off,1);fpt_be32(p+off+4,(uint32_t)len);
 for(i=0;i<len;i++)p[off+8+i]=val[i];
}
