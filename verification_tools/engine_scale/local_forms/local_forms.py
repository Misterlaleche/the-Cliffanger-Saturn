"""Six R06 operations, reusing the verified compact helper's data semantics.

Fragments use already-decoded primitive locals and its original finish.
Only ordinary RAM is specialized; misses continue through the intact R06 body.
"""
FORMS={
 'andi_reg': '''
   result=(u16)D(reg)&source;cpu.d_regs[reg].w=result;
   sr=fnz2(sr,result);cost=8;ER_LOCAL_HIT(0);goto finish;
''',
 'andi_mem': '''
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffeu){
#ifdef ER_SATURN
    u16 *local_p=(u16 *)((u8 *)board.ram+(local_physical&0x3fffu));
    result=*local_p&source;*local_p=result;
#else
    result=ER09_R2(local_address)&source;ER09_W2(local_address,result);
#endif
    sr=fnz2(sr,result);next+=2;cost=20;ER_LOCAL_HIT(1);goto finish;
   }
''',
 'move_word': '''
   unsigned local_address=A(dreg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffeu){
#ifdef ER_SATURN
    *(u16 *)((u8 *)board.ram+(local_physical&0x3fffu))=source;
#else
    ER09_W2(local_address,source);
#endif
    sr=fnz2(sr,source);next+=2;cost=12;ER_LOCAL_HIT(2);goto finish;
   }
''',
 'move_byte': '''
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(local_physical-0x194000u<0x4000u){
#ifdef ER_SATURN
    source=*((const u8 *)board.ram+(local_physical&0x3fffu));
#else
    source=ER09_R1(local_address);
#endif
    D(dreg)=(D(dreg)&0xffffff00u)|(source&255u);
    sr=fnz1(sr,source);next+=2;cost=12;ER_LOCAL_HIT(3);goto finish;
   }
''',
 'add_long': '''
   unsigned local_address=A(reg)+(s32)(s16)ER09_FETCH16(next);
   unsigned local_physical=local_address&0xffffffu;
   if(!(local_physical&1u) && local_physical-0x194000u<=0x3ffcu){
#ifdef ER_SATURN
    u8 *local_p=(u8 *)board.ram+(local_physical&0x3fffu);
    if(!(local_physical&3u))dest=*(const ram_long *)local_p;
    else{const u16 *local_w=(const u16 *)local_p;dest=((u32)local_w[0]<<16)|local_w[1];}
#else
    dest=ER09_R4(local_address);
#endif
    source=D(dreg);result=dest+source;
#ifdef ER_SATURN
    if(!(local_physical&3u))*(ram_long *)local_p=result;
    else{u16 *local_w=(u16 *)local_p;local_w[0]=result>>16;local_w[1]=result;}
#else
    ER09_W4(local_address,result);
#endif
    sr=fadd4(sr,dest,source,result);next+=2;cost=24;ER_LOCAL_HIT(4);goto finish;
   }
''',
 'add_word': '''
   source=(u16)D(reg);dest=(u16)D(dreg);result=dest+source;
   cpu.d_regs[dreg].w=result;sr=fadd2(sr,dest,source,result);
   cost=4;ER_LOCAL_HIT(5);goto finish;
''',
}
MEMORY_FORMS={'andi_mem':{'next':4,'source_arg':True},'move_word':{'next':2,'source_arg':True},'move_byte':{'next':2,'source_arg':False},'add_long':{'next':2,'source_arg':False}}
