#import <AppKit/AppKit.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <objc/message.h>
#define C(n) objc_getClass(n)
static id m0(id o,const char*s){return ((id(*)(id,SEL))objc_msgSend)(o,sel_getUid(s));}
static id m1(id o,const char*s,id a){return ((id(*)(id,SEL,id))objc_msgSend)(o,sel_getUid(s),a);}
static void v1(id o,const char*s,id a){((void(*)(id,SEL,id))objc_msgSend)(o,sel_getUid(s),a);}
static id para(int style,int indent,int todo){id p=[[C("ICTTParagraphStyle") alloc]init];((void(*)(id,SEL,unsigned))objc_msgSend)(p,sel_getUid("setStyle:"),style);((void(*)(id,SEL,unsigned long))objc_msgSend)(p,sel_getUid("setIndent:"),indent);
 if(todo>=0){id t=((id(*)(id,SEL,id,BOOL))objc_msgSend)([C("ICTTTodo") alloc],sel_getUid("initWithIdentifier:done:"),[NSUUID UUID],todo);v1(p,"setTodo:",t);}return p;}
int main(){@autoreleasepool{setvbuf(stdout,0,_IONBF,0);
 dlopen("/System/Library/PrivateFrameworks/NotesShared.framework/NotesShared",RTLD_LAZY);
 NSString*PS=@"TTStyle";
 NSArray*al=[m0(C("ICTTMergeableAttributedString"),"allowedAttributesForModel") allObjects]; printf("allowed %s\n",[[al componentsJoinedByString:@" "] UTF8String]);
 id s=((id(*)(id,SEL,id))objc_msgSend)([C("ICTTMergeableAttributedString") alloc],sel_getUid("initWithReplicaID:"),[NSUUID UUID]);
 NSString*text=@"Made-up trip\nPack the 🎒 bag\nBuy oranges\nCall the hotel\nDone thing\nA table:\n\uFFFC\nLast line é\n";
 ((void(*)(id,SEL,id,NSUInteger))objc_msgSend)(s,sel_getUid("insertString:atIndex:"),text,0);
 void(^set)(NSString*,NSDictionary*)=^(NSString*w,NSDictionary*a){NSRange r=[text rangeOfString:w];((void(*)(id,SEL,id,NSRange))objc_msgSend)(s,sel_getUid("setAttributes:range:"),a,r);};
 set(@"Made-up trip\n",@{PS:para(0,0,-1)});
 set(@"Pack the 🎒 bag\n",@{PS:para(100,0,-1)});
 set(@"Buy oranges\n",@{PS:para(102,1,-1)});
 set(@"Call the hotel\n",@{PS:para(103,0,0)});
 set(@"Done thing\n",@{PS:para(103,0,1)});
 id att=[[C("ICTTAttachment") alloc]init]; v1(att,"setAttachmentIdentifier:",@"11111111-2222-3333-4444-555555555555"); v1(att,"setAttachmentUTI:",@"com.apple.notes.table");
 set(@"\uFFFC",@{@"NSAttachment":att});
 set(@"line é",@{@"TTHints":@1,@"NSLink":[NSURL URLWithString:@"https://example.com/x"]}); set(@"Last ",@{@"TTHints":@2,@"TTUnderline":@1,@"TTStrikethrough":@1});
 // an edit, so there is real history inside
 ((void(*)(id,SEL,NSRange,id))objc_msgSend)(s,sel_getUid("replaceCharactersInRange:withString:"),[text rangeOfString:@"oranges"],@"apples");
 id doc=m1([C("ICTTMergeableStringVersionedDocument") alloc],"initWithMergeableString:",s);
 NSData*d=m0(doc,"serialize"); [d writeToFile:@"gold-note.bin" atomically:YES]; printf("note %lu bytes, head %s\n",d.length,[[d subdataWithRange:NSMakeRange(0,8)] description].UTF8String);
((void(*)(id,SEL))objc_msgSend)(C("CRTable"),sel_getUid("registerWithICCRCoder"));((void(*)(id,SEL))objc_msgSend)(C("ICTable"),sel_getUid("registerWithICCRCoder"));
 id td=((id(*)(id,SEL,NSUInteger,NSUInteger,id))objc_msgSend)([C("ICTableVersionedDocument") alloc],sel_getUid("initWithColumnCount:rowCount:replicaID:"),2,3,[NSUUID UUID]);
 id table=[td respondsToSelector:sel_getUid("table")]?m0(td,"table"):nil; printf("table %s\n",table?class_getName([table class]):"nil");
 NSArray*cells=@[@[@"Item",@"Price"],@[@"Tent",@"120"],@[@"Lamp é",@""]];
 for(int r=0;r<3;r++)for(int c=0;c<2;c++)if([cells[r][c] length])((void(*)(id,SEL,id,NSUInteger,NSUInteger))objc_msgSend)(table,sel_getUid("setAttributedString:columnIndex:rowIndex:"),[[NSAttributedString alloc]initWithString:cells[r][c]],c,r);
 ((void(*)(id,SEL,NSUInteger))objc_msgSend)(table,sel_getUid("insertRowAtIndex:"),3);
 ((void(*)(id,SEL,id,NSUInteger,NSUInteger))objc_msgSend)(table,sel_getUid("setAttributedString:columnIndex:rowIndex:"),[[NSAttributedString alloc]initWithString:@"Removed"],0,3);
 d=m0(td,"serialize"); [d writeToFile:@"gold-table-before.bin" atomically:YES];
 ((void(*)(id,SEL,NSUInteger))objc_msgSend)(table,sel_getUid("removeRowAtIndex:"),3);
 ((void(*)(id,SEL,NSUInteger,NSUInteger))objc_msgSend)(table,sel_getUid("moveRowAtIndex:toIndex:"),2,1);
 d=m0(td,"serialize"); [d writeToFile:@"gold-table.bin" atomically:YES]; printf("table %lu bytes %s\n",d.length,[[d subdataWithRange:NSMakeRange(0,8)] description].UTF8String);
 id od=((id(*)(id,SEL,id,id))objc_msgSend)([C("ICTTOrderedSetVersionedDocument") alloc],sel_getUid("initWithData:replicaID:"),nil,[NSUUID UUID]);
 id os=m0(od,"orderedSet"); printf("ordered %s\n",os?class_getName([os class]):"nil");
 for(NSString*x in @[@"PAGE-B",@"PAGE-A",@"PAGE-C"]) v1(os,"addObject:",x);
 d=m0(od,"serialize"); [d writeToFile:@"gold-gallery.bin" atomically:YES]; printf("gallery %lu\n",d.length);
}}
