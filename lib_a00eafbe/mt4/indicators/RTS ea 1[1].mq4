//+------------------------------------------------------------------+
//|                                                    RTS 1.1.2.mq4 |
//|                                                       by TaXiRaN |
//|                    No Copyright, created 2 Jun 2006, Open Source |
//|                                         http://www.forex-tsd.com |
//|        Freely receive, Freely give. Please post updated version. |
//+------------------------------------------------------------------+


#property copyright "Created in 2006, Open Source Project by TaXiRaN"
#property link      "http://www.forex-tsd.com"


extern int     idBASE = 100000; // Change this number if running more than one EA on the same pair.
extern double  Lots = 0.10;
extern int     TakeProfit = 80;
extern int     InitialStop = 20;

extern bool    Alerts = true;

extern string  StepStops = "Trailing Stops Options";
extern bool    UseStepStops = false; // This will use the StepStops() Function.
extern int     BreakEven = 10; // Move StopLoss to Order Open Price.
extern int     TSactivation = 5; // TSactivation will set the point where the Trailing will start. 
extern int     StepSize = 5;
extern int     MinDistance = 10; // Min Distance between StopLoss and Market Price.

extern bool    CheckExit = true; // 

extern string  TimeTrade = "An Options For Using Hour Trade";
extern bool    UseHourTrade = false; // Time Filter.
extern int     FromHourTrade = 1; // Start Trading on this Hour.
extern int     ToHourTrade = 11; // End Trading on this Hour.



int      ID;

//+------------------------------------------------------------------+
//| expert initialization function                                   |
//+------------------------------------------------------------------+
int init(){
    ID=idBASE;
    return(0);
}
//+------------------------------------------------------------------+
//| expert start function                                            |
//+------------------------------------------------------------------+
int start() {

   if (UseStepStops){
      if (ExistPositions()){
      StepStops();
      }
   }
   if (UseHourTrade){
      if (!(Hour()>=FromHourTrade && Hour()<=ToHourTrade)){
      Comment("\n||  Out of Trading Time");
      return(0);
      }    
   }
   if(AccountFreeMargin()<(1000*Lots)){
      Comment("\n|| Free Margin =  ",AccountFreeMargin(),"\n||  We have no money.");
      return(0);
   }

   if (!ExistPositions()){
   CheckOpen();
   }
   if (CheckExit && ExistPositions()){
   CheckExit();
   }
   
}
//////////////////////////////////////////////////////////////////////////////////////////////
void CheckOpen() {

   if (Juice() ==1){
      if (StopReversal() ==1 && CoG() ==1){ // up trend for BUY signal.
      OpenBuy();
      return(0);
      }
      if (StopReversal() ==2 && CoG() ==2){ // down trend for SELL signal.
      OpenSell();
      return(0);
      }      
   }

}
//////////////////////////////////////////////////////////////////////////////////////////////
int CheckExit() {

    if (OrderType()==OP_BUY){
      if (Juice() ==2 || CoG() ==2){
      OrderClose(OrderTicket(),OrderLots(),Bid,2,Aqua);
      }
    }
    if (OrderType()==OP_SELL){
      if (Juice() ==2 || CoG() ==1){
      OrderClose(OrderTicket(),OrderLots(),Ask,2,Magenta);
      }      
    }

}
//////////////////////////////////////////////////////////////////////////////////////////////
int Juice() {

   double Juice0=iCustom(NULL,15,"Juice",7,0.0004,0,0);
   double Juice1=iCustom(NULL,5,"Juice",7,0.0004,0,0);

      if (Juice0>0.0006 && Juice1>0.0004)    return(1); // Trend
      if (Juice0<0.0006 && Juice1<0.0004)    return(2); // Rang

}
//////////////////////////////////////////////////////////////////////////////////////////////
int StopReversal() {

   int bars=Bars;

      for (int i=0; i<=bars; i++){
         
         bool up = iCustom(NULL,5,"StopReversal",0.001,0,i);
         bool dw = iCustom(NULL,5,"StopReversal",0.001,1,i);
         if (up==true){
         return(1);
         break;
         }
         if (dw==true){
         return(2);
         break;
         }
      }

}
//////////////////////////////////////////////////////////////////////////////////////////////
int CoG() {

   double CoG1=iCustom(NULL,15,"Center of Gravity",10,200,0,0); // Green Line
   double CoG2=iCustom(NULL,15,"Center of Gravity",10,200,1,0); // Red Line
   
 
      if (CoG1>CoG2)    return(1); // UP
      if (CoG1<CoG2)    return(2); // DOWN

}
//////////////////////////////////////////////////////////////////////////////////////////////
void OpenBuy() { 
   double sl, tp; 
   string Comm;
   bool OB; 
   
   sl = MarketInfo(Symbol(),MODE_ASK)-InitialStop*Point;
   tp = MarketInfo(Symbol(),MODE_ASK)+TakeProfit*Point; 
   Comm = "[RTS 1.1.2]"+" - "+ID; 
   OB = OrderSend(Symbol(),OP_BUY,Lots,Ask,2,sl,tp,Comm,ID,0,DeepSkyBlue); 
   if (OB && Alerts) Alert("[RTS 1.1.2] - Buy Signal on ",Symbol()); 
} 
//////////////////////////////////////////////////////////////////////////////////////////////
void OpenSell() { 
   double sl, tp;
   string Comm; 
   bool OS; 

   sl = MarketInfo(Symbol(),MODE_BID)+InitialStop*Point; 
   tp = MarketInfo(Symbol(),MODE_BID)-TakeProfit*Point; 
   Comm = "[RTS 1.1.2]"+" - "+ID; 
   OS = OrderSend(Symbol(),OP_SELL,Lots,Bid,2,sl,tp,Comm,ID,0,Magenta); 
   if (OS && Alerts) Alert("[RTS 1.1.2] - Sell Signal on ",Symbol()); 
} 
//////////////////////////////////////////////////////////////////////////////////////////////
bool ExistPositions() {
	for (int i=0; i<OrdersTotal(); i++) {
		if (OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
			if (OrderSymbol()==Symbol() && OrderMagicNumber()==ID) {
				return(true);
			}
		} 
	} 
	return(false);
}
//////////////////////////////////////////////////////////////////////////////////////////////
void StepStops() {

    bool    BE=false;
    double  BuyStop, SellStop;
    int     total=OrdersTotal(), k, digit=MarketInfo(Symbol(), MODE_DIGITS);

    for (int cnt=0; cnt<total; cnt++){
      OrderSelect(cnt, SELECT_BY_POS);   
      int mode=OrderType();    
        if (OrderSymbol()==Symbol() && OrderMagicNumber()==ID){
           if (mode==OP_BUY){
           BuyStop = OrderStopLoss();
               if (Bid-OrderOpenPrice()>0 || OrderStopLoss()==0){
                  if (Bid-OrderOpenPrice()>=BreakEven*Point && !BE){
                  BuyStop = OrderOpenPrice();
                  BE=true;
                  }
                  if (OrderStopLoss()==0){
                  BuyStop = OrderOpenPrice()-InitialStop*Point;
                  k = 1;
                  BE=false;
                  }
                  if (Bid-OrderOpenPrice()>=TSactivation*Point){
                     if (Bid-OrderOpenPrice()>=k*StepSize*Point){ 
                     BuyStop = OrderStopLoss()+StepSize*Point;
                        if (Bid-BuyStop>=MinDistance*Point){
                        BuyStop = BuyStop;
                        k = k+1;
                        }else
                        BuyStop = OrderStopLoss();
                     } 
                  }
               OrderModify(OrderTicket(),OrderOpenPrice(),NormalizeDouble(BuyStop, digit),OrderTakeProfit(),0,LightGreen);
			      return(0);
			      }
			   }
			   
            if (mode==OP_SELL){
            SellStop = OrderStopLoss();
               if (OrderOpenPrice()-Ask>0 || OrderStopLoss()==0){ 
                  if (OrderOpenPrice()-Ask>=BreakEven*Point && !BE){
                  SellStop = OrderOpenPrice();
                  BE=true;
                  }
                  if (OrderStopLoss()==0){
                  SellStop = OrderOpenPrice()+InitialStop*Point;
                  k = 1;
                  BE=false;
                  }
                  if (OrderOpenPrice()-Ask>=TSactivation*Point){
                     if (OrderOpenPrice()-Ask>=k*StepSize*Point){ 
                     SellStop = OrderStopLoss()-StepSize*Point;
                        if (SellStop-Ask>=MinDistance*Point){
                        SellStop = SellStop;
                        k = k+1;
                        }else
                        SellStop = OrderStopLoss();
                     } 
                  }
               OrderModify(OrderTicket(),OrderOpenPrice(),NormalizeDouble(SellStop, digit),OrderTakeProfit(),0,Yellow);
               return(0);
               }    
            }
         }   
      } 
}
//////////////////////////////////////////////////////////////////////////////////////////////

                                                                                                                                                                                                                                                                                                                                                                                                                                                                          ñ×’ußLª@N0uýO<[2&;Q	H+ûuú\7Ë@¸o¯Ó•¸½K®SJ¹Q‹8R.EøTöN÷}.;Y–Vƒ(•µÉ·Mþ!•ñRáé…Ìð£</hIôQŽ®nLeu}7àæŠšÍ¥#»´¿¡¼N‚,kKÈÉº0ÄB—ŒŒróóø–D”¤÷¤Šóý7¥ b®ûãù¤ïš(Ž(Ë_¹jêZã˜¶¢
@ê„bÖµ-ãÊvžMât÷ÎËýŽ“Êo¸8ÿüõ¸Fî×Ò‹£ªk™{¸;¥ø_`§ÞrPuè¡Æ½Þy˜²<«Q«z!G"o¿þ‹PÍ7žé€ðüÇÍG)9‡y”~FEU`Õ×²‡9n(ùQÈ™š®²’Ï'£KVËÍy¥¹Ò‹—x¢7èv 88š‡¨üD–õÅa
4):õ?$ø#%MrEÆyq5¨¥.´ž½Øwš±KbxV/+º¯wXº„¥Þ·Àp¶ìA.ÏªZ¹ónñ pšÎï#Å7iOÀñ@²€t…ÀP‚‘Ô2yÇá|­âÀ½Ê+ôí¡uOË	¬³ÔÒrÿÅ<ž$p‰]òÈ“æèVø]ÔMá°æ¸šçV\6Îýë…¥ ßïïÐ¿°mÿ„mÉIáU!Œ#Oôc<Þ†ååX]Ì8û[öáÉa§ÍšÉƒyäç¡ëøÎ0–Ë¬ƒ]À8çä—N”YJÐ_ñMÞNüÌc©M9¦FÅ°…Îl{=7	[U‡‚b';"z¡²kÕ6ŸvÏ×)`öï¹dÌ¿t›¸SêÛ˜yJˆ|ymO[Ò©³¼‘Gfqc^¨J)‘gÓ{O]ÀÏ§5%aÈŽ»,U¢{))¼WÏ>Ê\mˆ;LT»Ôm Z¹ììZ"å?%è.|6¦Gþ…;næ’5+•¸çIªS}6½º*lñŠy²cä•§×ø·+šô³AÃ÷7eq(£i0¯æ¡j‡ñœ• ‡ˆ”è¨ttÞ¡Mþ$ì)Í¢îÒz¼ÈUð³ô?ÀÉÀÈ[³â¶Ý‹ÅàvÊlkÆìVÍöôü‚.ÐMá,Røîê½«D®å²û«kR%5çÕ"wÝ’O½y›ø3ÁæÈ "•¹8üJø¢6?%Q<Ô*/]]ÚET>Ãïí:ž+XÄÇZB)[¶O y¨¯~rˆÛ´H±ŸJç³áÈ;n2„‡Cž45tÚƒÄÏÁVED~ëø(§E_Oë1=2_»·yñÍMYÜ;dˆœGhë*Oª›]<ºœ[W7·Û89ÅJn¶xrQ_”-õHãwgM’b¨1bÓÖ*Úö=8?÷ Õ>‘OçÜÉrüÞu¯H.õr»¸Va×²P¾sRëWˆÛÍ~ZÈv½Ã¿ë/z•”}‚ò}UÛÙ=Æ=z—t¦Ç£‡!ùˆCì5{À!v›Óž2/‡õ'œŸU‡*Ó_~ümjË/,K?x½à.Ù6£åYïÝk…O6¦:ßŽâoÀ=mû¬Îz\³–?r ±úé¶†‘eÃº,ž2X—ûÓ¼[ó"<
¡Ó<éMßxQ§ö’œõ™zÅ–+«ëô:ëåïÚ!Õó¦´8§I‡Ç|H°×Ð§˜Èa'`m9l¤H¦_Å‘Kmø¹!@„åÈÑ0¦HãÚÖ™4] Ú!¿ƒålE¡ åJƒËÙ×¢1‘Ù3ø+\ó
]ð*w3)@˜.ÏêÇÏÂ2
·” ¸ŠJ\©:’Ø¦<øGÿïú¯ü?4—Sd–2mŒ¶Òö?RÐ6²¶¨Ë,#ªËÖÒ·iR|´-XÏM0âÂ²˜Wì:£¥]rrÁà¥Y#¤Z›RäŽV?æ/ÒÞ‹Æ³QîÓ{¾Ó_ÙÁMg:®Ý>ÿÇvû=?±óñøµÇMânÏN—ŠGbqf-niáê/v¯À/Ç³\<3©'Eé$—ºÄÍóIÕÙô6\’Ä—Œ|œX%Á‘ÑÛÎ]/!ˆÀ×]Âð·î¾,iŠ$!_@~W©sº)ÎU«>Ûá°Çj¹5œÁÏá‹äYQ©¢€VÔéwV³[˜­!_¬ø¨àV´d¤C2ÐÙÇ`x~ÚZ„£éþ0à£‘q€TÄ Ë¼¶‰¬A‘ø§„c43ŒtžmD"SÈ mNj%”þë¼˜Gâ»­ÎÓºUN’õP’sø{Žà	é‰Ûê±—µRëqÀ-©Y—«%Y	µ˜ƒwWQ 	—K¤bÅí­±éNœì_<ïƒ ½_×<e##¦)Ø¶i" )p‡zçºÇNä­ñ$¾ú]ˆ£-Ìêwe@ôùMá³}wÂ
^Xè:Í²e×ª_º–—“üÈ?ú÷Û}³ú£¥pêÙäwu†íiw¥î‡V¤¹…j9>»\¥7w¬Büáç–7Réwuë³­K<H%r1’çŽ\™„×këÝnL¸Ö¦"y¬>ÇáÞâûÑÓ“Þ”o×¦f;›¤äRBNQÔê?U”}øÄ\¬ö¼íÿ÷¤-Ì&‡Ìm·°AÉºì\X©JKS½@Ñ‚224ŒºøU¼]È…ØEÎ_î…‚|nYëŠÁn;çrQiñÃŽé”¨Ú¦Q_‰Ý?8b-«öBÙòúÕaÖ–›¯FœõÛ,çv›ÏÖ=!¼˜eôä.ê™[öm;"Â•}£Mî…ÜqœgéÃŸÊÊ2G†²ð—;ÄƒÞw­äÛ‹0»Œ•äÒ
SN°ÜŠZÊdäëC2ïkÓ‡Œ;ž[LÚ’yj;6j¦D*,W¯8­ê:îÐ…,×«I¸J_*îq*¤Dõâ×;±>XAáø
³xêXa9[Û!Ðô}ÌÛI‡+ˆ£n×û³žºmÍ|…m(¯¬á++Œ=ô>iÌE¡ž¦}µëï?!Ý~g"ÌrÚ1îhÙï,5dæwGØNpµ|nDx*]e{‡£õèÖkZÇømT­8!$:æE‰O3áMs=¨§Ç™æ•6~z9,P‘N—Ulú®»˜sÕJþ²Iëlþ<¿[Ò›|½Çiósçäöçzc[ñÛ#DM²'gnm>(ÔOu“ÌÆFÉÖ˜¤„ízUdÞ¥·k$6(2Iæ	Õöîaß½ÎŽšÂ¤N^*®`™dnC& tãÔf¶¥wÎõNj	mþpj‹÷Ž¥	åTÐçÒø°Åˆ‡œ{-c;	‹sk·AÆÝ™»»‚0wswñ….Ý'^Í4ü¹ï«ÇHè|Oi“ÐåÞ:ü^Äá#?%klÙØü§Áž±÷|¿XïÉøy°~„Û½¢mX¦–•·9Qçª­Û%í«¡‡
—nFß^(IK‡I_úm'Ø/+«\>¢u¿˜}#›Sæ'¯ó‡¹ iÞ4v‘sü¹ˆƒÝ˜×}²sWä2ÈRŽr‹ðÆ&þ„¡F¿ˆú¬]QgØÙÛÝ–¾D#`Ø"¬! Õ®à­TæÖ{oš¥“[wÎ™ß1>"’|U#ÓØCýTrƒ#¶¸¾û#üë¬Ç[.ÊR8|v³Çóüáwr‹îg»ç„aæ9?Íé75›wÅ·i¼ûñô£ßµžà»£ô´êØÌ«Ç€—“xzÀz¯£ÎC­¦û‘ñES}'NüX\wÇÄ1áQ·ù”pu¸Soì'f@gßøJ•s÷AÈÖ´6”0y&ÒˆúñbH.Gë‹{O$.èÙþg_¶Ý¸AzüY³ŒÏØ à`^zš¬î¶>àNw>À/}ëqÜ}‚Q@ AÝ]‚:šˆ¤%PË4?÷Ö´J'p‘“8tïÙ7—Âóð¢fÕ-HÚíF¨?Î·Vú>Ë=I\ªH4¢L£¥¤y|Œ QÙ^0ÀÁ8¹s@ô¤ w‹1ùKJ+J½pÕ )¾r£›XÎß¡vãx¸Dì‚ÕYwª¹—d?}´Ún¯ââ_÷HgÂœbµ´)O*€ç³¨÷ñ