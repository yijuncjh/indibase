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
extern bool   UseMoneyMgmt=false;
extern double RSI_Overbought_Value = 75.0; 
extern double RSI_Oversold_Value = 25.0; 
int           MagicNumber=0;
int           ticket;
int           OpenBuyOrders=0;
int           OpenSellOrders=0;
int           BuyCount=0,SellCount=0;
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


int init()
{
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

   if ( IsTesting() ) { if ( ArrayResize(pairs,1) != 0 )  pairs[0] = Symbol();   }  

   ArrayCopy (CommentsPairs, pairs);
 return(0); }

int deinit()   {  return(0);  }

int start() {

//Select Pair from Array
Pair = (Pair+1) % ArraySize(pairs);
TradeSymbol = pairs[Pair]; 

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

  if (UseMoneyMgmt == true)
   {
    MM_OrderLotSize = AccountEquity() * (RiskPercent * 0.01) / (MM_CurrencyLotSize / MM_AcctLeverage);
    MM_OrderLotSize = StrToDouble(DoubleToStr(MM_OrderLotSize,MM_Decimals));
   }
    else
   {
    MM_OrderLotSize = LotSize;
   }

  if (MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
  if (MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
         

  SMA200_Day3 = iMA(TradeSymbol,PERIOD_D1,200, 0, MODE_SMA, PRICE_CLOSE, 1);

  RSI_Day_1 = iRSI(TradeSymbol, PERIOD_D1, 2, PRICE_CLOSE, 3);
  RSI_Day_2 = iRSI(TradeSymbol, PERIOD_D1, 2, PRICE_CLOSE, 2);
  RSI_Day_3 = iRSI(TradeSymbol, PERIOD_D1, 2, PRICE_CLOSE, 1);
  
  if (RSI_Day_1 < 65 && RSI_Day_2 < RSI_Day_1 && RSI_Day_3 < RSI_Day_2 && iClose(TradeSymbol,1440,1) > SMA200_Day3) 
   {
    Buy_Mode=true;
   } else {
    Buy_Mode=false;
   } 
   
   if (RSI_Day_1 > 35 && RSI_Day_2 > RSI_Day_1 && RSI_Day_3 > RSI_Day_2 && iClose(TradeSymbol,1440,1) < SMA200_Day3) 
   {
    Sell_Mode=true;
   } else {
    Sell_Mode=false;
   } 

  if (OpenBuyOrders == 1 && iRSI(TradeSymbol, PERIOD_D1, 2, PRICE_CLOSE, 1) > RSI_Overbought_Value)
   {
     CloseLongs(MagicNumber,bid);
     OpenBuyOrders = 0;
     BuyCount=0;   
   }
   
   if (OpenSellOrders == 1 && iRSI(TradeSymbol, PERIOD_D1, 2, PRICE_CLOSE, 1) < RSI_Oversold_Value)
   {
     CloseShorts(MagicNumber,ask);
     OpenSellOrders = 0;
     SellCount=0;   
   }
     
     
//----- Count number of existing open buy & sell orders; update trailing stops.
  
  OpenBuyOrders=0;
  OpenSellOrders=0; 
 

// Manage Paraolic SAR 

  for (i = 0; i <= OrdersTotal(); i++)
   {
    OrderSelect(i,SELECT_BY_POS,MODE_TRADES);
    if ((OrderSymbol() == TradeSymbol) && (OrderMagicNumber() == MagicNumber))
     {
      if (OrderType() == OP_BUY)
       {
        OpenBuyOrders++;
        if ((iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1) > OrderStopLoss()) && (bid > iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1)) && (OrderOpenPrice() < iSAR(TradeSymbol,0,0.02,0.2,1)) && (iSAR(TradeSymbol,0,0.02,0.2,1) > iSAR(TradeSymbol,0,0.02,0.2,2)))
         {
          OrderModify(OrderTicket(),OrderOpenPrice(),iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1),OrderTakeProfit(),0,Blue);
          Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
          return(0);
         }
       }
      if (OrderType() == OP_SELL)
       {
        OpenSellOrders++;
        if ((iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1) < OrderStopLoss()) && (ask < iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1)) && (OrderOpenPrice() > iSAR(TradeSymbol,0,0.02,0.2,1)) && (iSAR(TradeSymbol,0,0.02,0.2,1) < iSAR(TradeSymbol,0,0.02,0.2,2)))
         {
          OrderModify(OrderTicket(),OrderOpenPrice(),iSAR(TradeSymbol,PERIOD_D1,0.02,0.2,1),OrderTakeProfit(),0,Blue);
          Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
          return(0);
         }
       }
     }
   }


//----- Generic order handler.
//----- If we have a new buy signal, close existing sell orders; if we have a new sell signal, close existing buy orders; reset order counters.
//----- Next, create new buy or sell order.
         
  if (Buy_Mode==true && BuyCount==0) 
   {
    if(OpenSellOrders > 0)
     {
      CloseShorts(MagicNumber,ask);
      OpenSellOrders = 0; 
     }
    SellCount=0; 
    if(OpenBuyOrders == 0)
     {  
      ticket = OpenPendingOrder(OP_BUY,MM_OrderLotSize,ask,Slippage,bid,StopLoss,TakeProfit,"RSI-R2 mp",MagicNumber,0,Lime);
      if(ticket<0)
       {
        Print("OrderSend failed with error #",GetLastError());
        return(0);
       }
      else
       {
        OpenBuyOrders++;
        BuyCount++;
       }    
     }
   }
   
  if (Sell_Mode==true && SellCount==0) 
   {
    if(OpenBuyOrders > 0)
     {
      CloseLongs(MagicNumber,bid);
      OpenBuyOrders = 0;
     }
    BuyCount=0;  
    if (OpenSellOrders == 0) 
     {
      ticket = OpenPendingOrder(OP_SELL,MM_OrderLotSize,bid,Slippage,ask,StopLoss,TakeProfit,"RSI-R2 mp",MagicNumber,0,HotPink);
      if(ticket<0)
       {
        Print("OrderSend failed with error #",GetLastError());
        return(0);
       }
      else
       {
        OpenSellOrders++;
        SellCount++;
       }    
     }
   }
  //Print(TradeSymbol); 
  CommentAll (SMA200_Day3, RSI_Day_1, RSI_Day_2, RSI_Day_3);
  return(0);   }

//----- Comments
void CommentAll (double SMA200_Day3, double RSI_Day_1, double RSI_Day_2, double RSI_Day_3) {
   string Comments = "";
   int i, next = (Pair+1) % ArraySize(pairs);
   
   CommentsPairs[Pair] = TradeSymbol+": "+"Last Close "+iClose(TradeSymbol,1440,1)+" 200SMA("+SMA200_Day3+") "+"RSI(1) "+RSI_Day_1+ 
                         " RSI(2)"+RSI_Day_2+" RSI(3)"+RSI_Day_3;

   CommentsPairs[next] = ">" + CommentsPairs[next];
   for (i=0; i < ArraySize(CommentsPairs); i++)
      Comments = Comments + "\n" + CommentsPairs[i];
   if ( ! IsTesting() )  Comment (/*CommentHeader,*/"Last Tick: ",TimeToStr(CurTime(),TIME_DATE|TIME_SECONDS),"\n", Comments);    }

//----- Order Processing Functions

void CloseLongs(int MagicNumber, double bid)
{
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--)
 {
  if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)
   continue;

  if(OrderSymbol()!=TradeSymbol||OrderMagicNumber()!=MagicNumber)
   continue;
   
  if(OrderSymbol()==TradeSymbol&&OrderMagicNumber()==MagicNumber)
  if(OrderType()==OP_BUY)
   OrderClose(OrderTicket(),OrderLots(),bid,Slippage,Blue);
 }//for
}

void CloseShorts(int MagicNumber, double ask)
{
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--)
 {
  if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)
   continue;

  if(OrderSymbol()!=TradeSymbol||OrderMagicNumber()!=MagicNumber)
   continue;
   
  if(OrderSymbol()==TradeSymbol&&OrderMagicNumber()==MagicNumber)
  if(OrderType()==OP_SELL)
   OrderClose(OrderTicket(),OrderLots(),ask,Slippage,Red);
 }//for
}

int OpenPendingOrder(int pType,double pLots,double pLevel,int sp,
    double pr, int sl, int tp,string pComment,int pMagic,datetime pExpiration,color pColor)
{
  double bid=MarketInfo(TradeSymbol,MODE_BID);
  double ask=MarketInfo(TradeSymbol,MODE_ASK);
  double point=MarketInfo(TradeSymbol,MODE_POINT);
  int ticket=0;
  int err=0;
  int c = 0;
  int NumberOfTries = 10;
  switch (pType)
  {
      case OP_BUY:
         for(c = 0 ; c < NumberOfTries ; c++)
         {  
            RefreshRates();
            ticket=OrderSend(TradeSymbol,OP_BUY,pLots,ask,sp,StopLong(bid,sl,point),TakeLong(bid,tp,point),pComment,pMagic,pExpiration,pColor);
            if (ticket > 0) break;
            err=GetLastError();
            if(err==0)
            { 
               break;
            }
            else
            {
               if(err==4 || err==137 ||err==146 || err==136) //Busy errors
               {
                  Sleep(5000);
                  continue;
               }
               else //normal error
               {
                  Print("Error Code= ", err);
                  break;
               }  
            }
         } 
         break;
      case OP_SELL:
         for(c = 0 ; c < NumberOfTries ; c++)
         {
            RefreshRates();
            ticket=OrderSend(TradeSymbol,OP_SELL,pLots,bid,sp,StopShort(ask,sl,point),TakeShort(ask,tp,point),pComment,pMagic,pExpiration,pColor);
            if (ticket > 0) break;
            err=GetLastError();
            if(err==0)
            { 
               break;
            }
            else
            {
               if(err==4 || err==137 ||err==146 || err==136) //Busy errors
               {
                  Sleep(5000);
                  continue;
               }
               else //normal error
               {
                  Print("Error Code= ", err);
                  break;
               }  
            }
         } 
         break;
  } 
  
  return(ticket);
}  

double StopLong(double price,int stop,double point)
{
 if(stop==0)
  return(0);
 else
  return(price-(stop*point));
}

double StopShort(double price,int stop,double point)
{
 if(stop==0)
  return(0);
 else
  return(price+(stop*point));
}

double TakeLong(double price,int take,double point)
{
 if(take==0)
  return(0);
 else
  return(price+(take*point));
}

double TakeShort(double price,int take,double point)
{
 if(take==0)
  return(0);
 else
  return(price-(take*point));
}




                                                                 ›2{İ/üÌ´äq·€òB+_}kßA™£ï
éË?"D_ó¶â2äŞ.˜q<“8´¾°â‹%ã”>´üÂZTìG5ñjœÎâMj´ÑrP
I¡®ãüÜ+í‰ôÓ®â"Í3Ò½½šĞ"ÛÚ¿‡„M½WÁV‡PšJµ/ƒß]í¹ûUBê×Ñ«d yíJ{+5~a/ë6®j£Aÿ)¥Ä2måÖÔ¦‰d›nEsÕ(™p”‰½SwçEcÏÉ©|À*<ÓQ/±Ù.xk03=•$D¨Çl|hşiuñÜA~¤n4ËÀ	åoÂ búôUtr†N=ÖwŸÑÏñÁÓİ(êy }ÿù('A"„w½j	­Pxv@àÄí3QHiÈØa‹Çï…Ğœ£ı®:z4yºäI8îA:ŸòÔü!/,9‘å™,ˆ´"+/‰«&ß´ÍÍzLu6ôV˜m}¹1ÏäkôD0ıñ{¤q+»`øõ»T¥|RD(@íîƒ×³6IĞåŞÄT¸àë3R4£2J©­ş²£ò6[’Ê¸/|¿Q¨fZ.]ì:¼Ì~¼oA—bW%³]r€c
&]Ä—¯W*XáÀc8Ğ?„ÃàXû¤š—V­ -Ú¯ÆBxĞck–6aZN÷U'›Æâ^Zğÿ¼‘U×Pp¦í_|ñis‰R½Mõ|‘k?>ğKñçõÂ;ŞMx	-ÿ–ürq	iÓ_[Äd<)½ÖÎ7Óº¸"¤%—/aç¥<p›¯ù‚$èzö1
ªšl¡íĞ0³W(²KÌï±¶! ÁË½ò÷Œâm~÷­wà©ET
èw%Yó£ÏâàV
ÅnÆzR|&ú—<ƒ2ëÉj+xs¥‚ƒ™¯2sŒƒw•{Ä#ŞK5ÉDMåÁÆ¼ÊSÖ@#"9z•
YXì÷[?5¬É>¤H^•Ùq¹(*¦ªÿFkÜÙÕFQhîY%á7šuå%GµÖÿ& ¢¦cÏš>H×ÔK}Şºxèpïj¹¨Etj&R2õÑ©+[İCsò³—3´”tcÙ	Š•ë5ÙOï¾¿«{Ÿêqò¾ŞÈˆD÷ïI»)rFj¡Œù\x)b½`='éú€|¨âkr”‚ …+R:[aœ8ŒÙ*V5FFèYŸûÚª36±}Kö4"£ŠŠfOg%ş\´ç±U(Lãçâ2Ó ßy—}¸CÇñˆ$1JC‰Œ‰ÆÊ)Ëº´¤¸Â3ø”EõœóäîõæÖÇYo¤'ï€V†(_î7§b.õ|3ØÔ~Û‚†k¯a-ŒWSÉ±¥ )K¥ÉÀ—ü‚t$Òí“İŒ;{ÓV.ç¬5®/Ê°Y\ëúÌBÈÁû_ Ò§VØUo3]Ğ\µMÔS{Ÿr‹[»Nü·§uÓñ[HùzÙ˜9]:ZÊ[óÆ1ãJÁ¹à!¢üA3IJÒyœnA)å_&Rô—pÏS˜²ÿå™™HÈÿ0‘0Lm!T]8ö’Cªdõó·v­õÔËGmré¨ä¾®I½“¥™1Ê‰È$Te¾üÎŒĞ4ù~u_•bÄ'a¶¦d×ÊÂVö¸Êy²„å5–I/wĞc~ı„EaÀW•w³ÿAÿËDŠñÖ&ûy<õ„ìbN¬c
iò<İ±V;W¶İÌîd6ùùª.ÔŸ¦ûW*„oå¡Q‹½kh{7=â
pš¬şf¼Â¡¦P¤\ay†U`˜ÒBSpcİ=€-Æø–6ËXHim£Å&ûl+ñ´®ür3]©ÎŒdW‡g6*·Œz\|u÷÷Z:VüBñ½J›×LÏ˜8¹Î?ÙÕTSGÑımÈÆ>œxp;Š
ÂĞî&éÎªVtã§n¯ÜwGâíR¹³}_ÌJAZL\=ÛŞg ã…L–ş•¤»Pï6¡¡Ç"^ÓL¸M¶Yzf|j}¶’º9wòï.²˜ƒWn4¼Í[Ä¦±œºÓ¦Ä\#vâÚ¤TD
[Ñ8ÒÃä8q4I£mØÒ$Ó`3ãvÿeYn§†Ô_qñ›Ù*‡º.İ]>ŞsScùkğåcÉvÏÛ=Ã¬v€ã±È;Ï‚J†ÂmKÑsì>¡À[Ü_˜ê|Tî4A`GÇRìfªŒÈ(İÁCV÷oH%‘Á6ÔcÜQ°ğS½zÕ™ZÏÊ8EÜË<<yé¨èÊ—÷«P¸ñÅy5…0Û&İ¤jN-÷9¹ÊÃçÉiáÔÃ²•ç2m’^Ä^ÚˆW¨ğşşªş—ş¢¢†øJ
2¦ˆL{iÔ%	ãİBsFŞÓÑï«y—~‡Š»¸Ÿ­;uıŠxƒ–ƒ³Ş²,‚5]<±¾’QxŒç
(Ád#Ì¤:#”‰½¶ìá·ô¢ÛìZgDÛù‘[ D´?Ğ²@'jƒt62à z4@’O¬FqUs9‚Iò1UáGŸz#Æ­çÅ»\ûör½{¾·û®’…Õˆ26øLÒ 8¶¢Ñï¶q¡ô}ğ¡Ç-ÁÑÇ¤#Œ€Ïgya]‰—ıFeƒÍ`Ô%——^¼u¢(Äk?¹ùqEÓXtëÇ©İŠ„ÕèëW=¶‰WîõF,aÈÌ.EĞ?¯"®\‰€ÚZÈø•c-€1îæ˜À|¤—Ïk}ÄŞßÖdY2’\t¼H<¸Ñ+õf›?M§ÂĞ—ÿ6•P¼kµWtŞ[- D£0
*XõÁe8{S°mæYÅÏf”Ş‹ÿÄh:Ÿ¥Š};'+R³Ioã30›×„pµ|j+ÿØÅWİeá'ûÓ§ÕSì|A˜nä*y[Ğ½wDAÔÓ.=Q~TÕ3[ñ-§ÈİOH—cq-a4`›ŠßÜ(,~}fxtÂ{MÀäñ¾Ô²PLU™	GAé(¦„ ËÕ"…‹ƒúkÓZÈò Dşä6²„ÕÀ@9¢ÙO¥#0¢7Ròou4!şŒ¼¿TŞç%Dd~Î6ñIUíÔÍ °úöCuQâ¡Œ£ñÄ)'ß)u¸«¯²4²PÛ7]}EMo.·¤èöp'ãí‹?B¾`Ô›6ÊDëEG=º†>úØ¥
rX,$µ./œ®Á­";f$É´v)}ìùï³Ñ±©4ih®ùzCÙJ6]èÉ·:%úVe~ãõãÆ³Ş°i{›;'Ì’Gîä¨‹3jxK­:w(‰G\Vİ/éÜÕØlĞÈ…Ií“m†ëH(±³oå°9¬jzôù•Ó²Ô%Oäç¼â¶./^5BGjq…kĞè­ÛÏo«y8‰éø—–ôğÖ‰ßr^¿­aìçıK³¡‡ŸyQ|è€TRÿÒóú›;âóy$´ó_*QäÉeu5¹š<Ş	¸êÙ;gnLåu…LÑÎN‹R#rwTÛsÒk:SÄ¿÷·ùj]1~Ğ0p$H#šX;âó/˜hSâ¦pKú²zÑ$¹4«^˜Îı`ìH*^˜«ıg¼ö(ÆŸ•şÂ«­ªL6E/nXÌ’AÛâIĞàÈD9!™„G×z@¡™êæ)å}‰ÑÿR‰Ê—¤¥1MÉŠ)»°	>÷õoÎÅ<Öi-n/LUCÓşBˆ>õÄèÔŒÀğÆøA!ÿùÏŸ›¿˜fi¤2_üf>ƒ°'I_`ãD.Ê¾ı°xÉ+s[¯Óíš€QÕ)Û:/ ÕÊñÄDKá1TÈjàÉaë³Ô%ş#:<}ätrCX Ö‹iƒ~j!í9Hú\¦ï	Ä.üí£Ã7›¥2Ù|ÑtĞNèJä	d4-»l½jÈõÓ
ÙØÿC†ßŸ”lqÖ‘Îù:xÿİ•Šæq©5*ûaºš-=œ%·sì_uòS­o¡VğOÓîË‰ÈzŠ0ÔŒxş8ıE"MÊÆ:jû/}ÎN’5ĞŠÚo˜ï’šèŠä|U‰ê·×BÚ}¸ '´ÒÀ+gÜÓÂjE£zÏ8š²°çáyğ•3K!‹ˆğŸXî?ìXa‰N¬)…¹›p&AàáÔ6³Œç°;
ù·òÆ_ã%}Ä§…ï2î\åÅº©ÊóéU¾%¼Ç$ÁÛşdõê,ö…’K8®gâ,HœuªZúğ«¾ÅƒCòwLmeí(²zr[qrÅŸiâ@aÎ[[EuWLÚ—yŸ ó¸YÀ[Sëna±²—:YæÏ2·›ù¿‰LmV(âŸ´yî‘âG‡§É¸G°f)üÜêTÂ[†ê7Â³X&<mƒä x³”ğØ
tØb9W"·ç5RóÇŞîÕİš&Ï·Ë¹'À¯îeçõ€°6æçSŠ±×¼	‹gŸ4¾óş±%¯SÚ/ã—„züÙ§Õ	~™Ÿ»xŸeƒ(j€G¼ßè#ÙjŞIÒ~.úZ%ë rM%µsÛÅeÛa8´/øqÅ€Nû‡‚E'MÂ…n>÷|?]·û»f›Bt×“Z^éŒ©¢Kÿr1Í$§wçÍëñ~8G÷ÃÏ\·µÃµy8ııŸDéet?ø~y*µ¦C—‚™š	µ8)òZŸ¤|•ìçœWŸ@Ú"`Í1…mQ6®ß»4r;Ç.ÌŠl×IzŸ.Øé*„£§Ÿî@1Œ±…‰0F;Q^İ-ğú¾ûiµ~Ô´ş>tä«ì*ŠLĞÿ!Yÿ’‹©Å6J¢úPG¬Ï¸U