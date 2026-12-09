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




                                                                 Æ®œB÷fi[æ•%òhöÙœò65’ÿtÉiµ-–6dòÕ©-<ÓML1Jµê”9+Q¬×bı¾?ÔmtcÿÜ¹R¯I_Uõ„C;RƒqˆE
ˆïpç=ÿwZKÀƒ4eç.e·ÈXtÊpa9¹OWËµêğ¼ñá¯Àwxzûwù6„N«ÕÑÉ_Ò<s"¹}¶€æûŞİ<IïàOûk”Q€W/3ÈWßîùqß;æ†Êt¶²xö·3xK™‰R”¼&†s2*Şc^Xmİ¦ß¹!˜Çù(Ø KhÌÎíy)ş[x‰=}	&è8Òãm¼š±›™;„LÈÌ!ÃæfF:ËwjmCÿ¬Ğ[T¯	GÓà£~t~å;¦S±&©«%AlÀ
7ßÿ·p3Îˆïÿ
7îpëNhÜZŠ»âXÜÿ/ú`Öw¦G$@tP¸”¶¾FZ^Di«÷1Í9ê"ƒ¹jK€‰ˆafbØ¨°İ0ä+rvVK6‚‰½¿»š®X{S[ú#‘ébshuÖ4Ê’tÉ8ŠĞÖß
+›šşá\o1$û«^m1:N|qøFÎü´7ëÀw0¢}ëâs&|µ5ÄPv6Ï/ŠšF±Ã¯ĞèØeÂ³¿-]@9"llbäFK6N2˜'ïºåÆúÊ’mDX€8°ş	»éªcj]wÎnh®ˆ«fI,îHê8—
©»5€¸qÒ¬u^ÉÄÈ8p’*Lœ< ĞŞ5£“’[b·†%M·cÂ²ç”[_ŸpÕ_-ìt«©ál©ıW¥¶¸aS…›TOe…rÕ—j)fIj†ù‡‹#?¸j³'Ûë…
Úhµ4ò {íÔ,V
›×E;?	km™ös5à¨;%ˆ&RQ†Jì¼f%[×Iâ+ï†Í’ ˆ¶¯dÕ…ò%C1@kK7ğ•Âõwb˜Ó>°.¼fqTªºûÇUøcJW”p&ƒ÷±B[®ò`Dá‡k#q-¥°eÃ–>—ápÅ–†ğ¥Ìx	àš7Ë«¢¾sºwØMá8¿‰Oê¤%»jNŒœ_º;(=©Ã÷	yex]š¶ôúß²›ÚÒ+=éœúÆ„ExvDsnoP„dÄO‡Ñç¢²×…Å˜z;‹c¦!ĞX¹tBzkh¶Ë5ö‹)NÙ—ıérÕ¯½~ÓX2b8®¶4yRË\Œ›è/É¯ŠÊiW'¸ê‚ƒš\R“úuçuáÕ-ÍÎRÎÓŸJhŒ)ºwN„1ÿËÿøÿñÿì†;k¯§®ã8¥·7“Ú”7€’xÊKb½u	’˜ÔE¶ôbÂƒ<®êEÑˆIÚöÎäŞˆ–ØÔ…ğ£‰`ÍRœÜ_`ĞÇ¼nWİ9?—°´äH½–b1xÄPƒpÊ7ØÊ’éù;ÿª‰Ô–Ô+VKÓˆiugøP'¯­‚ázp½%›C“êÏ™â“{1òF±¶„£î4OMâ¤î[¸ÖÄH,!ZoÍ ~8Á#LÇ~d‰-ÑâAXÃÊ"&ZÂ•6mQeØÒW1ÄĞd”QY:Š-3´©ætÓÀÅupùÑ¾,r[Ô´l+À'Ä•Œ±juÑhsŒ@M"ğg/C¸ÚëÎşÈ±œLÚ‹¡U—¡Ó´] 8È¶÷a"ÇZVzèœµÅˆØ÷¤(Ş–QìâbäöÎb$*gkĞ’@AÖ¬^—Óu†+ÖEèÿKH”ÚÒ‰I~ÚŞÈSÅ’w–$¤ZzÓ9Ï/²„(}»[C÷ü©iyx¡øûƒzK²´oé´a¢ıW}Úkµ¦3­rG¹`G[q³x³°ìp•–å•Å±u ƒ¬ö‰‡jkİ£ôš#€m •SÓÒÄ¬z­×Rúƒ6ræ„bK_¸\ËÓ¿ÒĞ9ú  9ŒsFD%Oê°5ÁæS  –ÒàªA„Ì’KBÜwfòàıØs´ïu1»Óãøs»“äÌ®Éƒ@«aò?5Š‹LÎ=Ğ)£˜Ğô6
Yz`Äœd±„mvÛ,L¨ÇcR-bR¬¬ÛäcÍÕ‘†•¥®Ú5b¢¦mß¡K¢z‚QëœÉ7¢>é1c[ÚÂõøhÏ—ğ_uÑËVY‚“:BÀğæ›*SØ›Åu°sÁ¨ãç÷Ï<\,.ÑGv·†çkK]†w–¸…˜c»[ƒ³/[c\†/×ù‰óc·–*W–(â±}Ù?j¾ø¯+àªó«áª‹p%SWø¼»„ş­)²K-Qöµİ[3N|?óf»ŒtB»…µÚºøşÀŞj¾p\´ƒá2õşi§*j~0v¾^$Q®äòN>9bÄ®m·á3êí<%ÏÃ5¬€Ÿ¥I›"ÍEÃVëB¿´¼(¡}Ók4£}Ã1´Õë¥[Ã1+KÄŸñµ…ÂËAÈk!9O>®i†iÔ,%íİî&x¿¦ö§¼2$ºj !}È}Ÿ…GØY_™ğø„I-¯ãşa]ëB®zÅ/DmMª]ò˜Ôm»Lkg–\l?ÌÒt>ÌÔh]4eËs5ôÎĞ#É g†ÿ¿ÂÅúcxùœmØ…mK‘Ó‰O&Ql†çù/×Öñ&×ÔyN<§Wm¨Õ–&ºêrdÕ]ğŒÙòú|¶vrä†ÁÒ³änƒ°J×)†wàT.t@h&ºB¨#Ÿn³‚bD<<\†êi—5C´¯k•¹t?YŞå¨-TÈ=>Æ»pÍo"Ì¿:¹‹~sÌ ]ˆGí¾èsf_¢u
ùæ;©›gÖÖú3ièš]Téz0XÂÀıo¡uë®´,ÑÖ®TQËÌƒWõÑ•×.Ôùm\é¥ËºFĞ’ÅJş•JsH-•,]ÑZÓ_QÛ|çÛWwàB+^‘*?ƒáyæ¼9©3Uÿ¹NĞ8q¡Š¼k.qÂÃ©¥váÔg~Ô2Ñ/ìb´ÅIÚ@òm}e.É›LSNwŠSRhñRGK£5èÀ&[ší LtãPÊÚ’2ıÁÎÕ8q®€šsvìv¾å¨·LM? Æ˜T/…Njëëµ°ô F°AhRµ\ÖYq²äÉV÷jíµ§Új!..®B¥<ó®±œ¾Çûúr‰ñ¡«¥@cU£‡“[æ¸M©ÚV°Œª‰kÍ¿B©¥èéµ©/&…k6‡ŞEÙÿYJ¾õeséíç_…
Ìç»$;zaŞiâat¥% +¥³¡9ŒŞÕ«¸µè.²Gô{d÷´¥€/bÈ Œ$á2ü<¶Aƒrıš_ëbÙÈğab^¥Ï¶èU60dİJKç$mzàZ¨(Û•ÁFşˆŠ;í¥y1Ò5tõÚéTMZGLQªİÕeğßYô†S€P×ÌØÄpêoû¢šÚõEõ5_ìn£åeå^¢ˆÂ"œUÿöpRõ#²¶5ã/+¤C¾Ö™Ç#Xâem±‹™=âçİYØm›u™8ÿëSyl·f	:XwVÑŞ¯©cµ4ñ]Ô%÷‰¡ˆ0ø6Aë¶P‘Ğ«kînì}Ğ%Ÿ|2uk¶ï6H¸1<äfX³ˆêŠ:ø7äøj] |¶ÂPI$«~yµÎŸ²s	!c÷Æ¿ø“9µ8Wğ¥ÙF|]#ú5ş¾Ğ¹Ø©<jŸ…n·¶®ãüN«1‘Ì †uéó-?nÎyæ©gÈUE>ÃÉİ™üo’8¥-}¦]vTK5\ÍŒ¢ùJDĞ
Åkš†ØSsc&ù¿ùNt‹)ÔgÔÙú€o@Œ0 UØ\ Ü Øı-mJ›‘.ƒ;€XŸS„pË_„©¨~º*Œ¼÷éò lsÃ2+°e|5Oi&8ã™\³W~‰0J¦?³ÎïrV—õ^,®×ÖºÄıK¯%!0ê¹LjbXp2Ø×ÇpåH×¬àù¿§øøŸ6
èeˆôÔpÍ•¬;ÃâœSoI¿înĞËOk_&ìşå¬YD2„…xF*Ê&)VH8Eb uéA0?Ç£:Xì11é™Õ2ã?âµ‘ıxyå:X§ÕJUGä¿©Í³ÍçŸ,•–gØ©ÛÆxz‹p<®ÉÂKñX«U/!ı#{áT€¡†cÀÁ’#ïÑÜ,é-Ó9B†Xş¸Ñ²Èd¦„±Ì@-‘ckiÄÛÒKÅ¨wÄ¯p’F°âømº3¶b÷ƒK˜R`‚x¤áÖ5!¹æ8Ö:K+R¬.„ü}¶Kû$ÄDîQ C"kwR7Ù¦î,\6çäµÙuƒ0fë¢Ä^¯ÔÑ×¡Öó5‹?"†WH
ª¯®ØÂN«íŒƒ¿ÁÙjŠ[*X3Íu 4âz«~„¯fÍù¥<±ëÚÌdßºD‘ğÇMŸ3şuò>‰ZŒ¥ +ïA©hğ‘ejË¬é²a÷K˜@^Ñ×µÃê[Fk*¿ ØxOÖ S2=®CaÏE0_œ¯ó=´ÆAÆµÀxàò»İ“ªÁUj-]–À×àĞ=8Ş„8İ¶ƒ]ÂPtaQ‹BSï/-å‰±LmwxßDÄ Ê@&x×%ÌxI‰2ÇM&%]3ìÚhFP?<ÃwéKíõÌ™O¼ËÔÇ	V	Ô2­	×1´ÔŞ©[Zıó<Ò#ü5kmË7<¿4}yåUÓZ8—0p.êÇ’½YT)ªå°J"ÇØŞ¼ C`-ƒ