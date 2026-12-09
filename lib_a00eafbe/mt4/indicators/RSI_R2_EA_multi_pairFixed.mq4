//+------------------------------------------------------------------+
//|                                                                  |
//|             RSI-R2.mq4 - Ver 1.0 @ 03/22/2007 by Bluto           |
//|                                                                  |
//+------------------------------------------------------------------+


#property copyright "Bluto"
#property link      "None"
#include <stderror.mqh>
#include <stdlib.mqh>

extern double LotSize=0.5;
extern int    Slippage=3;
extern double StopLoss=0;
extern double TakeProfit=700;
extern double RiskPercent=2.0;
extern bool   UseMoneyMgmt=true;
extern double RSI_Overbought_Value = 85.0; 
extern double RSI_Oversold_Value = 15.0; 
int           MagicNumber=0;
int           ticket;
int           OpenBuyOrders=0;
int           OpenSellOrders=0;
int           i;
bool          Buy_Mode=false, Sell_Mode=false;
double        RSI_Day_1=0, RSI_Day_2=0, RSI_Day_3=0, SMA200_Day3=0;
double        MM_MinLotSize=0;
double        MM_MaxLotSize=0;
double        MM_LotStep=0;
double        MM_Decimals=0;
double        MM_OrderLotSize=0;
int           MM_AcctLeverage=0;
int           MM_CurrencyLotSize=0;

//pair array ( IBFX mini )
string pairs[] = { "EURUSDm","USDJPYm","GBPUSDm","USDCHFm","EURCHFm","AUDUSDm","USDCADm",
                   "NZDUSDm","EURGBPm","EURJPYm","GBPJPYm","CHFJPYm","GBPCHFm","EURAUDm",
                   "EURCADm","AUDCADm","AUDJPYm","NZDJPYm","AUDNZDm" };
string   TradeSymbol,CommentsPairs[];
int      Pair = -1;


int init()  {
if ( IsTesting() ) { if ( ArrayResize(pairs,1) != 0 )  pairs[0] = Symbol();   }  
ArrayCopy (CommentsPairs, pairs);
return(0); }

int deinit()   {  return(0);  }

int start() {

//Select Pair from Array
Pair = (Pair+1) % ArraySize(pairs);
TradeSymbol = pairs[Pair];
//Identify ibfx mini tradesymbol
if(iClose(TradeSymbol,1440,0)==0) { TradeSymbol=StringSubstr(TradeSymbol,0,6);  }

//TradeSymbol MagicNumber Assignment
if (TradeSymbol=="AUDCADm" || TradeSymbol=="AUDCAD") {MagicNumber=200001;}
if (TradeSymbol=="AUDJPYm" || TradeSymbol=="AUDJPY") {MagicNumber=200002;}
if (TradeSymbol=="AUDNZDm" || TradeSymbol=="AUDNZD") {MagicNumber=200003;}
if (TradeSymbol=="AUDUSDm" || TradeSymbol=="AUDUSD") {MagicNumber=200004;}
if (TradeSymbol=="CHFJPYm" || TradeSymbol=="CHFJPY") {MagicNumber=200005;}
if (TradeSymbol=="EURAUDm" || TradeSymbol=="EURAUD") {MagicNumber=200006;}
if (TradeSymbol=="EURCADm" || TradeSymbol=="EURCAD") {MagicNumber=200007;}
if (TradeSymbol=="EURCHFm" || TradeSymbol=="EURCHF") {MagicNumber=200008;}
if (TradeSymbol=="EURGBPm" || TradeSymbol=="EURGBP") {MagicNumber=200009;}
if (TradeSymbol=="EURJPYm" || TradeSymbol=="EURJPY") {MagicNumber=200010;}
if (TradeSymbol=="EURUSDm" || TradeSymbol=="EURUSD") {MagicNumber=200011;}
if (TradeSymbol=="GBPCHFm" || TradeSymbol=="GBPCHF") {MagicNumber=200012;}   
if (TradeSymbol=="GBPJPYm" || TradeSymbol=="GBPJPY") {MagicNumber=200013;}
if (TradeSymbol=="GBPUSDm" || TradeSymbol=="GBPUSD") {MagicNumber=200014;}
if (TradeSymbol=="NZDJPYm" || TradeSymbol=="NZDJPY") {MagicNumber=200015;}
if (TradeSymbol=="NZDUSDm" || TradeSymbol=="NZDUSD") {MagicNumber=200016;}
if (TradeSymbol=="USDCHFm" || TradeSymbol=="USDCHF") {MagicNumber=200017;}
if (TradeSymbol=="USDJPYm" || TradeSymbol=="USDJPY") {MagicNumber=200018;}
if (TradeSymbol=="USDCADm" || TradeSymbol=="USDCAD") {MagicNumber=200019;}
if (MagicNumber==0) {MagicNumber = 200999;}  

//Assign Symbol Bid/Ask & Point values
double bid=MarketInfo(TradeSymbol,MODE_BID);
double ask=MarketInfo(TradeSymbol,MODE_ASK);
double point=MarketInfo(TradeSymbol,MODE_POINT);

//----- Money Management & Lot Sizing Stuff.
MM_AcctLeverage = AccountLeverage();
MM_MinLotSize = MarketInfo(TradeSymbol,MODE_MINLOT);
MM_MaxLotSize = MarketInfo(TradeSymbol,MODE_MAXLOT);
MM_LotStep = MarketInfo(TradeSymbol,MODE_LOTSTEP);
MM_CurrencyLotSize = MarketInfo(TradeSymbol,MODE_LOTSIZE);

if(MM_LotStep == 0.01) {MM_Decimals = 2;}
if(MM_LotStep == 0.1) {MM_Decimals = 1;}

if(UseMoneyMgmt == true)  {
   MM_OrderLotSize = AccountEquity() * (RiskPercent * 0.01) / (MM_CurrencyLotSize / MM_AcctLeverage);
   MM_OrderLotSize = StrToDouble(DoubleToStr(MM_OrderLotSize,MM_Decimals));   }
   else  {  MM_OrderLotSize = LotSize;   }

if(MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
if(MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
         
//indicator variable value assignments
SMA200_Day3 = iMA(TradeSymbol,1440,200,0,0,0,1);
RSI_Day_1 = iRSI(TradeSymbol,1440,2,0,3);
RSI_Day_2 = iRSI(TradeSymbol,1440,2,0,2);
RSI_Day_3 = iRSI(TradeSymbol,1440,2,0,1);

//Buy Setup  
if(RSI_Day_1 < 65 && RSI_Day_2 < RSI_Day_1 && RSI_Day_3 < RSI_Day_2 &&
   iClose(TradeSymbol,1440,1) > SMA200_Day3) {  Buy_Mode=true; }
   else  {  Buy_Mode=false;   }
//Sell Setup   
if(RSI_Day_1 > 35 && RSI_Day_2 > RSI_Day_1 && RSI_Day_3 > RSI_Day_2 &&
   iClose(TradeSymbol,1440,1) < SMA200_Day3) {  Sell_Mode=true;   }
   else  {  Sell_Mode=false;  } 
//Long Position Closing Conditions
if(OpenBuyOrders == 1 && iRSI(TradeSymbol,1440,2,0,1) > RSI_Overbought_Value)   {
   CloseLongs(MagicNumber,bid);
   OpenBuyOrders = 0; }
//Short Position Closing Conditions   
if(OpenSellOrders == 1 && iRSI(TradeSymbol,1440,2,0,1) < RSI_Oversold_Value) {
   CloseShorts(MagicNumber,ask);
   OpenSellOrders = 0;   }

//----- Count number of existing open buy & sell orders; update trailing stops.
OpenBuyOrders=0;
OpenSellOrders=0; 

// Manage Paraolic SAR 
for(i=0;i<=OrdersTotal();i++) {
   OrderSelect(i,SELECT_BY_POS,MODE_TRADES);
   if((OrderSymbol()==TradeSymbol) && (OrderMagicNumber()==MagicNumber))   {
      if(OrderType()==OP_BUY) {
         OpenBuyOrders++;
         if((iSAR(TradeSymbol,1440,0.02,0.2,1)>OrderStopLoss()) &&
            (bid>iSAR(TradeSymbol,1440,0.02,0.2,1)) &&
            (OrderOpenPrice()<iSAR(TradeSymbol,0,0.02,0.2,1)) &&
            (iSAR(TradeSymbol,0,0.02,0.2,1)>iSAR(TradeSymbol,0,0.02,0.2,2)))  {
            OrderModify(OrderTicket(),
                        OrderOpenPrice(),
                        iSAR(TradeSymbol,1440,0.02,0.2,1),
                        OrderTakeProfit(),0,Blue);
                        Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
                        return(0);  }  }
      if(OrderType()==OP_SELL)   {
         OpenSellOrders++;
         if((iSAR(TradeSymbol,1440,0.02,0.2,1)<OrderStopLoss()) &&
         (ask<iSAR(TradeSymbol,1440,0.02,0.2,1)) &&
         (OrderOpenPrice()>iSAR(TradeSymbol,0,0.02,0.2,1)) &&
         (iSAR(TradeSymbol,0,0.02,0.2,1)<iSAR(TradeSymbol,0,0.02,0.2,2)))  {
         OrderModify(OrderTicket(),
                     OrderOpenPrice(),
                     iSAR(TradeSymbol,1440,0.02,0.2,1),
                     OrderTakeProfit(),0,Blue);
                     Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
                     return(0);  }  }  }  }
//----- Generic order handler.
//----- If we have a new buy signal, close existing sell orders; if we have a new sell signal, 
//      close existing buy orders; reset order counters.
//----- Next, create new buy or sell order.
if(Buy_Mode==true && OpenBuyOrders==0)   {
   if(OpenSellOrders > 0)  {
      CloseShorts(MagicNumber,ask);
      OpenSellOrders = 0;  }
   if(OpenBuyOrders == 0)  {  
      ticket = OpenPendingOrder(OP_BUY,MM_OrderLotSize,ask,Slippage,bid,
                                StopLoss,TakeProfit,"RSI-R2 mp",MagicNumber,0,Lime);
      if(ticket<0)   {
         Print("OrderSend failed with error #",GetLastError());
         return(0);  }
      else  {
         OpenBuyOrders++; }  }  }
if(Sell_Mode==true && OpenSellOrders==0) {
   if(OpenBuyOrders > 0)   {
      CloseLongs(MagicNumber,bid);
      OpenBuyOrders = 0;   }
   if(OpenSellOrders == 0) {
      ticket = OpenPendingOrder(OP_SELL,MM_OrderLotSize,bid,Slippage,ask,
                                StopLoss,TakeProfit,"RSI-R2 mp",MagicNumber,0,HotPink);
      if(ticket<0)   {
         Print("OrderSend failed with error #",GetLastError());
         return(0);  }
      else  {
         OpenSellOrders++;   }  }  }
//On Chart Comment function call (displays pair data) 
CommentAll(SMA200_Day3, RSI_Day_1, RSI_Day_2, RSI_Day_3);
return(0);  }//end of Start()

//----- Comments
void CommentAll(double SMA200_Day3, double RSI_Day_1, double RSI_Day_2, double RSI_Day_3) {
string Comments = "";
int i, next = (Pair+1) % ArraySize(pairs);
   
CommentsPairs[Pair] = StringConcatenate(TradeSymbol,": ","Last Close ",iClose(TradeSymbol,1440,1),
                      " 200SMA(",SMA200_Day3,") ","RSI(1) ",RSI_Day_1," RSI(2) ",RSI_Day_2," RSI(3) ",
                      RSI_Day_3," Monthly Tick Count: ",iVolume(TradeSymbol,43200,0));

CommentsPairs[next] = ">" + CommentsPairs[next];

for(i=0; i < ArraySize(CommentsPairs); i++)  Comments = StringConcatenate(Comments,"\n",CommentsPairs[i]);

if(!IsTesting())Comment(/*CommentHeader,*/"Last Tick: ",TimeToStr(CurTime(),TIME_DATE|TIME_SECONDS),"\n",
                        Comments);    }// end CommentAll()

//----- Order Processing Functions
void CloseLongs(int MagicNumber, double bid) {
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--) {
   if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)  continue;
   if(OrderSymbol()!=TradeSymbol||OrderMagicNumber()!=MagicNumber)   continue;
   if(OrderSymbol()==TradeSymbol&&OrderMagicNumber()==MagicNumber)   {
      if(OrderType()==OP_BUY) {
         OrderClose(OrderTicket(),OrderLots(),bid,Slippage,Blue); }  }  }  }//end CloseLongs

void CloseShorts(int MagicNumber, double ask)   {
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--) {
   if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)  continue;
   if(OrderSymbol()!=TradeSymbol||OrderMagicNumber()!=MagicNumber)   continue;
   if(OrderSymbol()==TradeSymbol&&OrderMagicNumber()==MagicNumber)   {
      if(OrderType()==OP_SELL)   {
         OrderClose(OrderTicket(),OrderLots(),ask,Slippage,Red);  }  }  }  }//end CloseShorts

int OpenPendingOrder(int pType,double pLots,double pLevel,int sp,double pr,int sl,int tp,string pComment,
                     int pMagic,datetime pExpiration,color pColor)   {
  double bid=MarketInfo(TradeSymbol,MODE_BID);
  double ask=MarketInfo(TradeSymbol,MODE_ASK);
  double point=MarketInfo(TradeSymbol,MODE_POINT);
  int ticket=0;
  int err=0;
  int c = 0;
  int NumberOfTries = 10;
  switch (pType)  {
   case OP_BUY:
      for(c = 0 ; c < NumberOfTries ; c++)   {  
         RefreshRates();
         ticket=OrderSend(TradeSymbol,OP_BUY,pLots,ask,sp,StopLong(bid,sl,point),TakeLong(bid,tp,point),
                          pComment,pMagic,pExpiration,pColor);
         if (ticket > 0) break;
         err=GetLastError();
         if(err==0)  {  break;   }
         else  {  if(err==4 || err==137 ||err==146 || err==136)   {     //Busy errors
                     Sleep(5000);
                     continue;   }
                  else  {     //normal error
                     Print("Error Code= ", err);
                     break;   }  }  } 
      break;
   case OP_SELL:
      for(c = 0 ; c < NumberOfTries ; c++)   {
         RefreshRates();
         ticket=OrderSend(TradeSymbol,OP_SELL,pLots,bid,sp,StopShort(ask,sl,point),TakeShort(ask,tp,point),
                          pComment,pMagic,pExpiration,pColor);
         if (ticket > 0) break;
         err=GetLastError();
         if(err==0)  {  break;   }
         else  {  if(err==4 || err==137 ||err==146 || err==136)   {     //Busy errors
                     Sleep(5000);
                     continue;   }
                  else  {     //normal error
                     Print("Error Code= ", err);
                     break;   }  }  } 
      break;   } 
return(ticket);   }//end OpenPendingOrder  

double StopLong(double price,int stop,double point)   {
   if(stop==0) return(0);
   else  return(price-(stop*point));   }//end StopLong

double StopShort(double price,int stop,double point)  {
   if(stop==0) return(0);
   else  return(price+(stop*point));   }//end StopShort

double TakeLong(double price,int take,double point)   {
   if(take==0) return(0);
   else  return(price+(take*point));   }//end TakeLong

double TakeShort(double price,int take,double point)  {
   if(take==0) return(0);
   else  return(price-(take*point));   }//end TakeShort

// *  *  *  *  *  *  *  *  END OF CODE *  *  *  *  *  *  *  *                                                                                                          *	´Ø7©»'Ğœ÷Æ_ò¾­KŒóµ‚Ìzì%ê>ù QzB—ñ—õÂ¸&–»¯Ä»²cäV¦ä¯ìQ±IìÇD?ÎlëlŞlKy´ŞÖÛjhø½^íIâuãËİo‡pæãíi/ã÷›©J¤›åi”óÃ–EÖöÓzêvT†„=Šù3éÍ5nş¶œº,/t°Lğäâ‘9†AŸ{ÀO£É#!xÙœdÒ×cm¸»×6Ôßğ©Âª»`÷]¼I¡j}DïíÈzÚ@~ÁJ…HU™´®õÜÕsDoÊ’y8I7mY¶ºõV¹Àÿ;_´¥Gm—]á7sÚûŸ™·t/‰Í8º²yÇ7¢ÍuÓ’S9‚2,Ùû$î½å¸ê†®É×Ÿ/ jÑÔZÜÇ=y¶déıi9ØúÎùzÕeê»jO¼¯AÔİd^Ì$¥Wa¼áÓ--åO1ôĞtSa~Ú‡zõ7ÈUœåˆÙñçc¤²ÔƒÒıOøˆeá|gRïŠˆY»©BÏÉ~…(W}µiyjÈ¿Ø€r·2ùÊ7“Ø'z(‘Ù³<·Ê“Í&l ü€Œ'ÓOÇÁ©WCdqô¨š5¤T„¼#R×Gmùó0³&àÇîå‹`ÖVõ?ø/åşøï¨\¿ÆññQÒ(A˜|cÛ+övÜ´qW¥‘	(€b Œ€™åƒVõp˜ê<Á=rº¹•8ÌIÊÉ×¢ğã©ˆ‰¤Gìœ©<²Äx€ÖÂ¿y{|òñÌûœ0>½–¨º³áyo–[’ $¦:I`7»\j €ó’5 Ì
x‡€–%—¸Å| J4LÏà Ã:„`Â8¶8uv™®äJ@õHOLCú-(°kLap.3åX¢ùgš9‹¶1‘?±0¾jÖÑœQ@àöôG:§NJæF×AA±d¾DD¨@>H˜%agNƒ³î]Tnò âR×¦à
Q@0êdõ¹9jJ®Aé’,éçÓÈğî*d3§é‚zİ½%6{ÑwÃI|4S2äU~ ë µÓXÄ¥-õ0|®èu™æÏT®è0¹x•YkÆ¡3¿ÛÉX¾TÑ6½¹ÙO¦5œx_“gã7Ev¡WçîIÇn©ô¥c) YI	²ƒ4s¢<5ˆ$dY…y
¸ˆ
Ùùi¹iÌ£ÒdçbC¡Eø {wŸUaXjÄ.°wßş…I“èø(: #gß%¼|l}‹ËqœüüñŞeÅƒğm‡¬/#ø¥Ô
)ÌØ²è‹ÄÀ*şBÄ•¬ï¼|¿á4ÀD`¶ğTâRÌ|¦´Î—²kn_ ²ï×Ã¬—Ñlíp-³iIåæª&İò$¯9(yr4Â>Şgå”Ö[YXá
!ŠqúP~ÆŸ"§Ôÿ)ßÌ!»Û'9—Ï gÎ ‹5s*êxj5é)U’ÉJ¸nî­d•P…ˆû–hÖ	Ÿ¶³-¦x¤ŸÊBXO²‹XGR9’RÉğàkÑB¦.¾ãiîŸv²Î¿F1o0>Ÿ6r}Û(go!ÊA¤Ø¬½5PŞ’
<•U&rEŸ‰´;µ¨Á¿t„tÒV¼AWÀ¶'¾Ğ±ŸW‚9Iáú ÄÔñqoÅú%+ãTƒvõL$Eü¡.»<¶™:öË6k«C\Nà¬*R ÄœuÒj9ƒ®_µlï\Á/´ZùÜóŞXºÿ7Ó¥+1(âóïcß;‘ä,Œv°KäsÆòËlowG_tıTIÔÔs¤£+/“™ÚŞôác¢Ó4íoÃO2¯>×3GSR\²ş;‡ºƒ-Ú{sîMT/RÜA\şYŞƒ–aCÃÄî"v®²' ñTÚè™Æ'Œ•íÓ±ïTÛ’ÈîÜ²ÒP¯Ó2œ2oñhËb¦TzƒË¹ÑŒ"ªšûulÙCÈ\üµm)¿†ŒØŸ´ş¤ÆÎ6ƒ}’OJbÖn*é!e×“jzŸ$ånH’üÇì=kIuŸ~a»–W»Oï|ıJÛùØÛ¥îÊÆÎıjPaI8‰Ê=£Şò;”!u8O¶b"nÊY9¼œ_Ç7Ğ¸j£—¹ÌYº[zr½üÌñé[C×ƒ,İ–!‹©?sVäÖ%f-YæRx­Õ3ş j!ì6Sj>RVˆÎ9¼o÷Î6ËGæĞëWŸ(ñ'|ëåÁïMâëî€ì²ÄÏMU9B†ûyvfùßŞvô‰’Å\“÷WÅZºü:³9{Óæé{ßtN“Z°âfáp«¬…¼Z.ó‚c\a1D_l‘	áŸ€ñ¨o]¦å]`á/C"cğH,vµqèŒŸËA!SÉ\=S`ÀZÕ)tØ+cóÖ[JjâYP)ÙkÔ6îÕ>UåüÅoÄ¨ç–Š%àğVJ*!®œ’Ï¦~ä/Æs·*(ÊÆhÙñôóU
GĞ±ÙJÅAÄÄÛø·[^¡ZşLöÊI1»„Şäië¢Áš^mZ$m ‡MaY#—ÓGÛo'˜Nëpƒƒ¬
1=Èçç¸MK YüüC?£%/]ƒ^g_æñ·G˜GÀs@¥¤*·¦¤M(Ìg‰ËYÏB…8:ÉÁÖŸy¶NGçB–4$ôû£%mÏ±W¾r©hwœ‰}oÁÚAÿ“R%¡TU”ÍÁ˜Yt ²9¹Jê;U!– MyŞå9«ª&ztëô!åqä4îıÇı‹6z>ËQ‚ÌË¯*¡PQàìÿå»¬úraìÊ@a2a*)döêXI˜VND÷DÃ“âÀ®ÆS¸¦6\:
¨,¶'^ aRNäP˜r$¡»âq,s;ÙJí\'ÛuÖyÌ2–éˆP*OÀ# crôäoÑÀUtZ¼Láe`µC*•ÜKz>n
È‘†ô?@ ¾g MVÙæáÅ/2]¤£%èeù]£¡T…ã÷Ú·Ğ ä#¹hïğLĞ–ıU´Çú÷g3‰FÚ«,wg•~»»{•”‰«õ–Ñì„ùW©â³*?VÖÖ>â~Ù¬™ï—…ÿu½}è3Î°Šb?y³Óè¥ş—ÔÛ—_ŒPm‰uıçµì1R'÷¡æs²õÛ–ˆ¾Ø•ô¡hO­pö¾ß8¦DÈºëG,u5»‡{æ‰W¬2+Š}×{äv/ÆÆåï—f¶V–Eu¨xg¯x]¶Õ3.ß
#¹»zX£{ªÀ3+»œ\­
ì«ZÚà&áb”£ ‹üşË/ÿşÿ2Ë37bã}jwFx7Ú”²şÂÑ´p7.EhqÇv%>“>?ycw|·ÉÉdÏkŞ‘ÁNnì´•öˆgÖ8ˆ4 ¥šğÒƒ©.ÀB®XáÅZÇá¢i«œ8Õ÷(K¿‹€ÊqÏP‰äyWÇàÆvJëhE¨$)±ê:•‰“É¨ÛÉ†ıA™baEş«O¢‡â«9øx3­ıtëÚ>™–€GJjœ¤²‹1´OHS¥¥uW‚…¨¥éÊ¿ëı²¡dé=•g v¤'ÊòƒòÊËŞ¾Jy^½¯€ï)ÎÔS„Õ¢¡dè29mÏŒ æsôO¾ë±±\‚³2á?mR…úèy•l2œñ®æÃš=>ƒŠƒû"î§ß¾å¥ÄDæ;¥dÚ‹{e“äĞpğÏ(•«ó¤Å±öÈhÑqí­ª&åd·˜ıQæ”ï†õ¤Î$BÙò.â4ñ šùHC ‘Èèúè8ÍGîÉ¿Ëß¿Äsê8øÍÄ‰oâ¬668*—}¡Mø[(lÔèSnQXQªiB˜ò2œe
ÚY-/•¥ê¼Õİ‰Cc‰ê‰‰¸ŸvÙ5ò÷zVxZ»„him^QÚÖ®0höí$SFÂkqÙzÅ=Øƒª…ë)?V(£’={´¥øæWl
çAÛ·oÍ¥<¹Njù˜T#¾i“¡Gq…"Ù¿²õl[ÀÆí±vG¯zyÕ‘kÊÄŒØ.}D}R²æŠŞÍ®l	`P­*¸A›Ä£}M+Å‡!D~Zx?|Ş·¢ß}#E+]qŞ^#iWí¬^|qQY«8«m	Â6¥,»İ»Lâ/ 3•ˆ·ipè‡F‰Ş±÷`™t {ú# 	@èCªÊR­PĞ I tfÑøËd^ÀX-©°P1ÿæô!%2VÄ™ù2­Td
xÂBQä({”äçD¿§Ë¡á¤õ.¤û‘DRmÜÇ“k{àëôEÇ˜!<€x´Å;‡x’ã«æ ¹Ğ÷R•ntÖä%t¹¡kì„°äÜP-¿<k“íüëÖ+1Kpñ+†pB‹Š {"Èhvˆğ¾‘œ´g>Aäe!É›D,¨b/x'×ş›HŒµ¹vx@ p€Tó0y™µ0Ø9}¨DÍaÚÅ'CşúZYÚQKàÂ$
ìÎÓ85¹¨hÏ´a3‚€ó¦H$Aå“†TÃìÇ«8ôãÊìú™`Q7W(¤B26t‡mîú7 %î%"rKôIŠ=×©Í*![GE³0)„ˆ6Ò*à8²BÔ„&Q±´Æ}2Õ²7şäA‡>ÑmQû“Ûb?9ÒõªİßìZÉ6}™òNYõ·¦¼}˜¿kÚÄ»zÜÌŸ9ÜJYĞT$ıê&Y’šëèÿpÜÉĞç×…ƒì“v
+.¼kZŸš)q?¹ÉTY7na