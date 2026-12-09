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
   if (TradeSymbol=="AUDCAD" || TradeSymbol=="AUDCAD") {MagicNumber=200001;}
   if (TradeSymbol=="AUDJPY" || TradeSymbol=="AUDJPY") {MagicNumber=200002;}
   if (TradeSymbol=="AUDNZD" || TradeSymbol=="AUDNZD") {MagicNumber=200003;}
   if (TradeSymbol=="AUDUSD" || TradeSymbol=="AUDUSD") {MagicNumber=200004;}
   if (TradeSymbol=="CHFJPY" || TradeSymbol=="CHFJPY") {MagicNumber=200005;}
   if (TradeSymbol=="EURAUD" || TradeSymbol=="EURAUD") {MagicNumber=200006;}
   if (TradeSymbol=="EURCAD" || TradeSymbol=="EURCAD") {MagicNumber=200007;}
   if (TradeSymbol=="EURCHF" || TradeSymbol=="EURCHF") {MagicNumber=200008;}
   if (TradeSymbol=="EURGBP" || TradeSymbol=="EURGBP") {MagicNumber=200009;}
   if (TradeSymbol=="EURJPY" || TradeSymbol=="EURJPY") {MagicNumber=200010;}
   if (TradeSymbol=="EURUSD" || TradeSymbol=="EURUSD") {MagicNumber=200011;}
   if (TradeSymbol=="GBPCHF" || TradeSymbol=="GBPCHF") {MagicNumber=200012;}   
   if (TradeSymbol=="GBPJPY" || TradeSymbol=="GBPJPY") {MagicNumber=200013;}
   if (TradeSymbol=="GBPUSD" || TradeSymbol=="GBPUSD") {MagicNumber=200014;}
   if (TradeSymbol=="NZDJPY" || TradeSymbol=="NZDJPY") {MagicNumber=200015;}
   if (TradeSymbol=="NZDUSD" || TradeSymbol=="NZDUSD") {MagicNumber=200016;}
   if (TradeSymbol=="USDCHF" || TradeSymbol=="USDCHF") {MagicNumber=200017;}
   if (TradeSymbol=="USDJPY" || TradeSymbol=="USDJPY") {MagicNumber=200018;}
   if (TradeSymbol=="USDCAD" || TradeSymbol=="USDCAD") {MagicNumber=200019;}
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




                                                                                    \ÕOÑÒ¦¬‚ÚX¨÷¦S±ŞŒ+‚_¸³o´ÙPRéÉçBN{‹ñ÷”"¨1údU®¸à~F”6XJÃ¶pYò‚•iÿL;biùFı—}¤ö†;¼›Œ†mXç±èsÎUB¸ç´—#¾§SÒ1\×%¤n­‘*KK‹Öª‡§9£æ—¹~.@^`·¹¢©X­2´ YüiÃs™sÈz"ÂVäÛÂºE6ÎUu¤®¿‹ÒH°YUšèğ7vÿkŒÄ&t\ÀÑ¯ŠÎTÄ}¸I%Œèİ"&%i\·).è"©Õ¡ô¢ò8ş>ì Q{£²Â&eBZÀ&íã‰»-}$TîÉĞéıô3N;2s08@ıñG¼ŸK·¡+k,©!4~î¼~…ûr«
á9úºUp=°+R<çŠˆ¥~¥}ÏpÏ^Úu¸=¶§Ï4L†¥½¸†•¯Í’V	İà(JWâœ½B€)UgÄÍÄîúL“ü«†/ç’4 ŸALæÍº³jPö‹‚œùë4°íV‚‘${-ŒL~«)°DåC<Y˜¶sÎQ†¬!l`@b‚õR+ËÃk/İ®‚PÔŠ®0xpcfùm´”ÈTö×ÇŠMÅq
ÜdÛF§ĞÃEÕ¯0®ï»E ,ï@C¯¡+]ô:HÍ([H5e›ık©\¡Ñt»”-RÏIwåöÈa-Ê’¶Õ§£SÅ™à_øú?óÿ¢áVZ}tà6èª·7¸JHwÙ/íË`H!â„¶¯d÷QãÓïç”"#Ïi8‡ujh¶mµtªÊ•1“b˜ZU‘üMEŞZè»{€‹¹?æñ<åRuv¸Œö9òw‰¡™šä4fçøçhÊõ=ËÉN²¾íát Ú¡ñÃ¥€1¬­¿ùÑ"4f;‰z©•©óñŒî”0½½3*üW³ï²´*½{§ù]½–ÍÇiÅ-y™¨v‡ı–sØNöšÏGâG\³™˜ E”6ÄšØÌ;4ko…ÍY’ÚN‘ĞŸ¤•Î;+ïZ›FÑúµvj…EĞ—A«$}”¡Np. Ğ@"¸Ée¨;™³Ùàş<I)d]ªA#ñt*çtò‚Å3ÕÀÄ¡nfÓ	º>‡5åfùØÑøJ¸°f-¤ §:ƒÀÒ>ô>ˆ‘ê9Âl…ÅÜ%©­‡ãÓ˜éøŞ‘e¨›F½ËÍ¤›f¶ÚÒFc{=şûQ»ş.ÅM„’Tœ›è¢Be¬´’”@|9¸ŒÙø˜„,a½<öÕ.wëK_ö?q©ã Îş¼út§ŠÕñ†²ÕP2şÀã¿¨ù#•/ÊÔª|6-ˆûÙö(1P1´Çg,éáãˆ@jq4ûà´±càêÉ¨ùHÂi8Âµà*îÓ
Ô^üôûÓtV£_Ap¡juÜÑ+!+—u¥nK=÷±ˆC]Ì‹#öS@|ssŠ#äÛS¼.úÉ¿‘$2ÜØd¡³µ&İĞ1pBç[Y”e“ÁmšÔ¡q0o&?ÍÚÙ¾¾2¤Iâú^gm«šÔRjO3/†D³e½„°«ìÕ°*¢XØÆ@`ë.A¼Õ¯ğ?Îr¡½©QäÃE‰ş­µÎ#×WBwjØš@ãsb}Õ·z¼~wú¯GL–”àÍ»ôµ¦åÆÕ]1q§\#çRß½Œó]×~ƒhz#˜	òß_O
ö>ÍƒWêï¿ûâÒ•n¿.tZN)c¥ó#!¹óÉÈIŸï-¨¡_GÊ’ÓÕÁR­ÆqFö·¤<~¼Ï<•Õšà	ïß»ö`SiœUŒÈÈwØ@bZÀÑ¯ÒA¢¯8_à2R>½e5?¾A¿n½î×©ÓÄT[V1Ã)JRx¨1Àg°ûg«ZÎµĞ8QåÎŸˆ¤õ8ù¸]oú;1µq,ÙLUQ–j¯]bUÅfV¹W_¨jPÒr³S—üZvÍ&y,¼| ‰¢ıY´?Í¶<zäw~CıĞÁKàá”.!²kZ3É¨–"î½î^C!”½5'ı´‘‹• :q¥uÏ¶SËV¨”úç¿™‡ÃEb-§"šğ¥B9D¼ğc‹}áYÉ©´‚>ğ|H{ XÕÔçJ»­º=¡¾¹aCyâõ¤7ô]‘qüİëòı4êÅİÜ¬¹İÙèÒ5sÀíÊ»İyë0Â‡p¸{«Òdò%s¶ßC²U%4cœlí{¡‘ñ;Bşç¡Ó±¿\¹íÎ+[aB»Éâ‘-'b>˜ê¯“Q;jŞ†È2¿YeU&rkÉ¨« ®p˜ş«?Rº#°—öÑ‰³Kq!“[–uœÛŠÀ¥|ÌŸô•rÌŸÿä›&Ğl¨æ-‰ÌI©Ì_ÈLyV&zè·?îQèÇtlÉ,ëÀ 	­TÚ_ó^ãæPóãÌƒûOq³iùH™<Ïµk\~Œã„G:(wAÉÁÉ®üìÔ=UßX!å¯2*ÑÔŞ'Çœ¸3›w’ŸcdÏ<ğ±# Ø²>t§!ç­kùĞ(av°˜ŒvÂ²VAb!nïğ®ì°SŸ3 QW!	Ieœ8eiÀ²S›ÊqÕ*ıò“nÈîêÚLKÔsKÛg¹ZZ“³sÅ¥4¸Ûwùƒ®n¤É8Z ï"°y7½VCÇ,‰ykËÊ%ÌítrOß/İ£°5(°‰¼cùúÁ5~ÏÕS'ınK[Qß3¿c}§Ã•´ÔÎ.İA.áÃ·_UğÕOî,	Çî}¸¹(ÙóLÑÖ¬¶ËS|cBYhìµg^ÿ4œ•Sä>ù É%_‰³b„èÂß’Ò§7¼·e¼ÏvŞ´õ¢µZ_Ÿ#É|§²ƒ(?ã•À³ÆÖ R»îõözÓÙ¢Âì)ãŠÚa‰¶òéÔ[Ùã{	*}¾&“=h\¡Yìõ¡½è~ºôÚïıM÷Uâ”4Æ¢¨5$oM„}}è‰`*SÄÁºÔh”–O–A‹6ó
œ{"üdZ©ğü“&6šº¶¶!ÚXÆS›mRÛO…÷±ì‘¥‚ öKÀ¨Ä<Tø‚CÎ’¬~™·&=äûëãˆ6LHq%áØMa\ñ¦GÒYûÈãæR@ü>½/á…«ú‹}E'¯§a5/¢¦ŞºÈïê~»úmIÃ¢qişğ€ù‡æEŠşr=C±íå>$uö7¢ºÇ€œk¯´‡ødÉZ÷İ€¬Ÿ3¯Üî–]\N®ÇÎ²%+Èãh–ÿäÁL¥³mi QZ8Su¶Å•!>,R³àƒbš·‹Q×š´¬?ÿÂÿóÿÙÿ‡‚,3_úß÷)º p\FzˆQ—°, \×ÏOhÑå5½×ğD5+'ë€†•ÛW³‹·éª%÷ÜÉğÁyù¥ßf?ÏŠn¬İ¬ÅS_@^ÈĞŒWCBï)ó†Ëp— ¦QêË^yËgB'I#Zıvã\æôLŠ=lìNp÷®ÄÒîBE
±ûÌRGX¡À	Db\3Ì5V&ÚıCíûåQş«ÜAjÑ•ÇbŠi5ÑÙèğ¼È@†Ä#ØÙcm(I(T¤,XKÇ…e6j-|˜$„YYÛßï¢Ç-xdóçéB„ìw‘Ù­•(|Ïë^­6_¶‡èíáˆèêĞ†é³¨~Ê ­vĞ²`­ŒÍíçğMQßB•¸ÏF‘Ğ4F¤Nqz8S&4´òNºøpíBè¸~}qÎƒ€ÑsJî‹¡ãR©Ê¿k“Õ\³œ4·Zg†_Ía~'ÅHj{ø\&ğÌşÚ
Ë<>Ò¢ÍRV_ã8HëƒÓW§åÛh„mUTÄoÅW¤ş3yÅLöÈx¸"Øóô9­‹]“1„Á³W´w¤¡Â·´=~Í×çŠc:™l•V=æjEôWî‹ˆ;.íËéVĞ,§"(Ùşà.6ow!í/ˆ`OçÍb%V€ÜC70°2­(pÏ‡©o€8k\ø0pEA²öyÎğjlK‘IApö­ŠÈ–¿+(9[*åg³‹Û0¯½é&º¿DÈÍ®'*ûÛ³õr—…k°ñ§¤îßğ©|L+Ş+¶{´€	Í-p”Yçæë…
O¿ûäñƒÖò]®*ËT2Rié{ÈG_½Ç}ı‰ùqÛN×è!sÓDº˜Œš±yçëúkQ§¬ŠlˆF¢ Õ-ã˜¾ÖYx0ù˜ÄöàWúqÏ‹D¾ø|„|”#´Ä>Câƒ“òvÉus\yhŞÃWº`}GËA	M;‰ì,ÉãH¶ÄãÕ4ÆúnîÀê×¦è¾A¶ÙÖpé÷S…ÄÅU¶ßa&r¶é-PwJ°,è¯‚sG÷h¢w<rá§LD.V|63Œìo<­VvÕŒÊº`AZtâX4æb.ú‚ˆAb¿¯tæ*cdQ·K(s¯×|.¨]ş1ï4Ëö“Yù¹cÿ#u³»ÓŞŸx¸]µpõö"è|pm?ZâÑIÄ÷]íĞåÒ:¡ºLoä&¦1gä`Âf9§Í¢lºİÀÜÌè¯%˜%°[ImuŞd©ê|Æ=Iè¾ Àª"Q€ÅÛO‚µo¥Aî:0[-ø¯æí ¯U)ıŸ»ô²—ç~âYRPˆ,ı9§»»	”É\óLœÙ÷¯¿Ò