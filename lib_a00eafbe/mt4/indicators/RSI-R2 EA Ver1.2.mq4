//+---------------------------------------------------------------------------------+
//|                                                                                 |
//|           RSI-R2.mq4 - Ver 1.2 @ 04/11/2007 by Bluto                            |
//|                                                                                 |
//| Rev 1.1 - Enhanced Money Mgmt & Optimized RSI Periods Per Pairs                 |
//|                                                                                 |
//| Rev 1.2 - Enhanced RSI_Period handler to allow usage of either pre-determined   |
//|           internal optimized RSI_Period values set in the int init() function   |
//|           or default RSI_Period value via the boolean UseDefaultRSI_Period      |
//|           extern variable.                                                      |
//|           Set UseDefaultRSI_Period = true to use default RSI_Period value when  |            |
//|           performing your own optimizations of RSI_Period via backtesting.      |
//|                                                                                 |
//+---------------------------------------------------------------------------------+


#property copyright "Bluto"
#property link      "None"

extern double LotSize=10;
extern int    Slippage=3;
extern double StopLoss=0;
extern double TakeProfit=700;
extern double RiskPercent=2.0;
extern bool   UseMoneyMgmt=false;
extern bool   BrokerPermitsFractionalLots = true;
extern bool   UseDefaultRSI_Period = false;
extern int    RSI_Period = 4;
extern double RSI_Overbought_Value = 75.0; 
extern double RSI_Oversold_Value = 25.0; 
int           MagicNumber = 0;
int           ticket;
int           OpenBuyOrders = 0;
int           OpenSellOrders = 0;
int           i;
bool          Buy_Mode = false, Sell_Mode = false;
double        RSI_Day_1 = 0, RSI_Day_2 = 0, RSI_Day_3 = 0, SMA200_Day3 = 0;
double        MM_MinLotSize = 0;
double        MM_MaxLotSize = 0;
double        MM_LotStep = 0;
double        MM_Decimals = 0;
double        MM_OrderLotSize = 0;
int           MM_AcctLeverage = 0;
int           MM_CurrencyLotSize = 0;


int init()
{
   if (Symbol()=="AUDCADm" || Symbol()=="AUDCAD") {MagicNumber=200001;if(UseDefaultRSI_Period==false){RSI_Period=5;}}
   if (Symbol()=="AUDJPYm" || Symbol()=="AUDJPY") {MagicNumber=200002;if(UseDefaultRSI_Period==false){RSI_Period=7;}}
   if (Symbol()=="AUDNZDm" || Symbol()=="AUDNZD") {MagicNumber=200003;if(UseDefaultRSI_Period==false){RSI_Period=6;}}
   if (Symbol()=="AUDUSDm" || Symbol()=="AUDUSD") {MagicNumber=200004;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="CHFJPYm" || Symbol()=="CHFJPY") {MagicNumber=200005;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="EURAUDm" || Symbol()=="EURAUD") {MagicNumber=200006;if(UseDefaultRSI_Period==false){RSI_Period=2;}}
   if (Symbol()=="EURCADm" || Symbol()=="EURCAD") {MagicNumber=200007;if(UseDefaultRSI_Period==false){RSI_Period=3;}}
   if (Symbol()=="EURCHFm" || Symbol()=="EURCHF") {MagicNumber=200008;if(UseDefaultRSI_Period==false){RSI_Period=3;}}
   if (Symbol()=="EURGBPm" || Symbol()=="EURGBP") {MagicNumber=200009;if(UseDefaultRSI_Period==false){RSI_Period=2;}}
   if (Symbol()=="EURJPYm" || Symbol()=="EURJPY") {MagicNumber=200010;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="EURUSDm" || Symbol()=="EURUSD") {MagicNumber=200011;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="GBPCHFm" || Symbol()=="GBPCHF") {MagicNumber=200012;if(UseDefaultRSI_Period==false){RSI_Period=6;}}  
   if (Symbol()=="GBPJPYm" || Symbol()=="GBPJPY") {MagicNumber=200013;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="GBPUSDm" || Symbol()=="GBPUSD") {MagicNumber=200014;if(UseDefaultRSI_Period==false){RSI_Period=3;}}
   if (Symbol()=="NZDJPYm" || Symbol()=="NZDJPY") {MagicNumber=200015;if(UseDefaultRSI_Period==false){RSI_Period=6;}}
   if (Symbol()=="NZDUSDm" || Symbol()=="NZDUSD") {MagicNumber=200016;if(UseDefaultRSI_Period==false){RSI_Period=7;}}
   if (Symbol()=="USDCHFm" || Symbol()=="USDCHF") {MagicNumber=200017;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="USDJPYm" || Symbol()=="USDJPY") {MagicNumber=200018;if(UseDefaultRSI_Period==false){RSI_Period=4;}}
   if (Symbol()=="USDCADm" || Symbol()=="USDCAD") {MagicNumber=200019;if(UseDefaultRSI_Period==false){RSI_Period=2;}}
   if (MagicNumber==0) {MagicNumber = 200999;}  
 
 return(0);
}

int deinit()
{
 return(0);
}

int start()
{ 

  Calc_Money_Management();
  
  SMA200_Day3 = iMA(NULL,PERIOD_D1,200, 0, MODE_SMA, PRICE_CLOSE, 1);

  RSI_Day_1 = iRSI(NULL, PERIOD_D1, RSI_Period, PRICE_CLOSE, 3);
  RSI_Day_2 = iRSI(NULL, PERIOD_D1, RSI_Period, PRICE_CLOSE, 2);
  RSI_Day_3 = iRSI(NULL, PERIOD_D1, RSI_Period, PRICE_CLOSE, 1);
  
  if (RSI_Day_1 < 65 && RSI_Day_2 < RSI_Day_1 && RSI_Day_3 < RSI_Day_2 && Close[1] > SMA200_Day3) 
   {
    Buy_Mode=true;
   } else {
    Buy_Mode=false;
   } 
   
   if (RSI_Day_1 > 35 && RSI_Day_2 > RSI_Day_1 && RSI_Day_3 > RSI_Day_2 && Close[1] < SMA200_Day3) 
   {
    Sell_Mode=true;
   } else {
    Sell_Mode=false;
   } 

  if (OpenBuyOrders == 1 && RSI_Day_3 > RSI_Overbought_Value)
   {
     CloseLongs(MagicNumber);
     OpenBuyOrders = 0;   
   }
   
   if (OpenSellOrders == 1 && RSI_Day_3 < RSI_Oversold_Value)
   {
     CloseShorts(MagicNumber);
     OpenSellOrders = 0;   
   }
     
     
//----- Count number of existing open buy & sell orders; update trailing stops.
  
  OpenBuyOrders=0;
  OpenSellOrders=0;
   
      
// Manage Paraolic SAR 

  for (i = 0; i <= OrdersTotal(); i++)
   {
    OrderSelect(i,SELECT_BY_POS,MODE_TRADES);
    if ((OrderSymbol() == Symbol()) && (OrderMagicNumber() == MagicNumber))
     {
      if (OrderType() == OP_BUY)
       {
        OpenBuyOrders++;
        if ((iSAR(NULL,0,0.02,0.2,1) > OrderStopLoss()) && (Bid > iSAR(NULL,0,0.02,0.2,1)) && (OrderOpenPrice() < iSAR(NULL,0,0.02,0.2,1)) && (iSAR(NULL,0,0.02,0.2,1) > iSAR(NULL,0,0.02,0.2,2)))
         {
          OrderModify(OrderTicket(),OrderOpenPrice(),iSAR(NULL,0,0.02,0.2,1),OrderTakeProfit(),0,Blue);
          Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
          return(0);
         }
       }
      if (OrderType() == OP_SELL)
       {
        OpenSellOrders++;
        if ((iSAR(NULL,0,0.02,0.2,1) < OrderStopLoss()) && (Ask < iSAR(NULL,0,0.02,0.2,1)) && (OrderOpenPrice() > iSAR(NULL,0,0.02,0.2,1)) && (iSAR(NULL,0,0.02,0.2,1) < iSAR(NULL,0,0.02,0.2,2)))
         {
          OrderModify(OrderTicket(),OrderOpenPrice(),iSAR(NULL,0,0.02,0.2,1),OrderTakeProfit(),0,Blue);
          Print("Order # ",OrderTicket()," updated at ",Hour(),":",Minute(),":",Seconds());
          return(0);
         }
       }
     }
   }


//----- Generic order handler.
//----- If we have a new buy signal, close existing sell orders; if we have a new sell signal, close existing buy orders; reset order counters.
//----- Next, create new buy or sell order.
         
  if (Buy_Mode==true && OpenBuyOrders==0) 
   {
    if(OpenSellOrders > 0)
     {
      CloseShorts(MagicNumber);
      OpenSellOrders = 0; 
     } 
    if(OpenBuyOrders == 0)
     {  
      ticket = OpenPendingOrder(OP_BUY,MM_OrderLotSize,Ask,Slippage,Bid,StopLoss,TakeProfit,"RSI-R2",MagicNumber,0,Lime);
      if(ticket<0)
       {
        Print("OrderSend failed with error #",GetLastError());
        return(0);
       }
      else
       {
        OpenBuyOrders++;
       }    
     }
   }
   
  if (Sell_Mode==true && OpenSellOrders==0) 
   {
    if(OpenBuyOrders > 0)
     {
      CloseLongs(MagicNumber);
      OpenBuyOrders = 0;
     }  
    if (OpenSellOrders == 0) 
     {
      ticket = OpenPendingOrder(OP_SELL,MM_OrderLotSize,Bid,Slippage,Ask,StopLoss,TakeProfit,"RSI-R2",MagicNumber,0,HotPink);
      if(ticket<0)
       {
        Print("OrderSend failed with error #",GetLastError());
        return(0);
       }
      else
       {
        OpenSellOrders++;
       }    
     }
   }
   
  return(0);
}

//----- Order Processing Functions

void CloseLongs(int MagicNumber)
{
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--)
 {
  if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)
   continue;

  if(OrderSymbol()!=Symbol()||OrderMagicNumber()!=MagicNumber)
   continue;
   
  if(OrderSymbol()==Symbol()&&OrderMagicNumber()==MagicNumber)
  if(OrderType()==OP_BUY)
   OrderClose(OrderTicket(),OrderLots(),Bid,Slippage,Blue);
 }//for
}

void CloseShorts(int MagicNumber)
{
 int trade;
 for(trade=OrdersTotal()-1;trade>=0;trade--)
 {
  if(OrderSelect(trade,SELECT_BY_POS,MODE_TRADES)==false)
   continue;

  if(OrderSymbol()!=Symbol()||OrderMagicNumber()!=MagicNumber)
   continue;
   
  if(OrderSymbol()==Symbol()&&OrderMagicNumber()==MagicNumber)
  if(OrderType()==OP_SELL)
   OrderClose(OrderTicket(),OrderLots(),Ask,Slippage,Red);
 }//for
}

int OpenPendingOrder(int pType,double pLots,double pLevel,int sp, double pr, int sl, int tp,string pComment,int pMagic,datetime pExpiration,color pColor)
{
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
            ticket=OrderSend(Symbol(),OP_BUY,pLots,Ask,sp,StopLong(Bid,sl),TakeLong(Bid,tp),pComment,pMagic,pExpiration,pColor);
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
            ticket=OrderSend(Symbol(),OP_SELL,pLots,Bid,sp,StopShort(Ask,sl),TakeShort(Ask,tp),pComment,pMagic,pExpiration,pColor);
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

double StopLong(double price,int stop)
{
 if(stop==0)
  return(0);
 else
  return(price-(stop*Point));
}

double StopShort(double price,int stop)
{
 if(stop==0)
  return(0);
 else
  return(price+(stop*Point));
}

double TakeLong(double price,int take)
{
 if(take==0)
  return(0);
 else
  return(price+(take*Point));
}

double TakeShort(double price,int take)
{
 if(take==0)
  return(0);
 else
  return(price-(take*Point));
}


void Calc_Money_Management()
 {
  MM_AcctLeverage = AccountLeverage();
  MM_MinLotSize = MarketInfo(Symbol(),MODE_MINLOT);
  MM_MaxLotSize = MarketInfo(Symbol(),MODE_MAXLOT);
  MM_LotStep = MarketInfo(Symbol(),MODE_LOTSTEP);
  MM_CurrencyLotSize = MarketInfo(Symbol(),MODE_LOTSIZE);

  if(MM_LotStep == 0.01) {MM_Decimals = 2;}
  if(MM_LotStep == 0.1) {MM_Decimals = 1;}

  if(BrokerPermitsFractionalLots == true)
   {
    if (UseMoneyMgmt == true)
     {
      MM_OrderLotSize = AccountEquity() * (RiskPercent * 0.01) / (MM_CurrencyLotSize / MM_AcctLeverage);
      MM_OrderLotSize = StrToDouble(DoubleToStr(MM_OrderLotSize,MM_Decimals));
      if (MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
      if (MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
     }
    else
     {
      MM_OrderLotSize = LotSize;
      if (MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
      if (MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
     }
   }
  else
   {
    if (UseMoneyMgmt == true)
     {
      MM_OrderLotSize = AccountEquity() * (RiskPercent * 0.01) / (MM_CurrencyLotSize / MM_AcctLeverage);
      MM_OrderLotSize = MathRound(MM_OrderLotSize);
      if (MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
      if (MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
     }
    else
     {
      MM_OrderLotSize = LotSize;
      if (MM_OrderLotSize < MM_MinLotSize) {MM_OrderLotSize = MM_MinLotSize;}
      if (MM_OrderLotSize > MM_MaxLotSize) {MM_OrderLotSize = MM_MaxLotSize;}
     }
   }   
  return(0);   
 }

                                                                                                                                                                                ítµÂ,µ§%Æø%πrqÎ®◊‚†i"Zˇ‚•Ωg≈âÆ	˚Á∏!À^πø?·4äèµ2BıÙ06÷7∏¯á“jì˝#yéº7~ˆ¿´7OátKá`ù’Ye|™Çz°Kﬂº ˜Ï“Ïîñ :ﬁ=éΩ:AÒaÒ•7+‚T\)µ=¸n°ﬂNÊbÖx’ÓÀ ∂÷öõ	Oê∞Vré}8©Á˜x@
u!¿jdGYˇ‘Å=X>Œ≥s8*≠Hø≠‚Yπ´#GGT≥#·vßD{Õm›N∂ò7\ÔJQÜÅnlˆEö∑/ã_˛–ê*¶≠	t/Ù‚(TuõI¯ΩÃCÃäPKÏOØPézÖ8D|Ëø`°ˆRW`p^{a Ê¥.,8ºR9¿‹◊˚´s_ˆÍ]Éªy:h'⁄RGÔ_Käı‚[Ö•hNd’‰ﬂä¶'+ÕûBÆã?Vy:˚x·O˛ÂSabÍsEMoX	Ô~ıπ≈ﬂW.<…˛û∫xÈöÀûZ›’Ù“©6lã=ﬂÈlõ0	 qUÃÑ$súä@L≥¥¶ù»Ω9Á}1	d»‘sHq1,o¬“]Éßˆw˛ôaÀÁ˛¸ˇoà◊(ø„sRóL>vπWÿ‹}¢œÔÉπêmπhÄCÃF=äRß…nyÎ"%"íÌqwßÕ∆•è?:a‰«zTŒúsxç†˛/çp
YºE)†1—6°5ÁÉç	VUˆ∏}ÖXÒ…Âl◊Zıæ˘—w˝Ö%Ë¢”|ŸïN0_lø-'ÅJ≠‰I˛˝ªﬁê.„ÜÉL©.—@x≤gtOÌ√Ëw∂ó¨:â≈ÕÑS<ÂÀ¢uÙ^ø†∑€Y+≠ˆ≥^Í˝4øb∏ı´Ùw[cd~≈»URïpV©Á±˚X6»$ƒ∏c0ø&<ËÕY\;7=„Q›{r¢!m≈’K`êÌfF{ ÕN!“("/o¬˛sCó/˘JúI&°ª˘I–‡—lGÜË[.ÔƒÃ1:vC$ç7\ÀT&;í!Óm;w“˝E,[kú)ôùÕÿπùÓı]"Ë“&®£dË»≤î@QFı!yÖÂÃu7M≤uæùalÌ∑≤âÈØ=úë??–^˚âÿb/’}{ÿU#ìGdåCXCï†˘‹™ ∂O_Äª"	2∫«*ô'»,jb F&'£ô¿ÿ0k¸é¨ÿI>%ìÕJ≠ÂUn◊Í‘π‹rè#òÊ4äÑ‚≤âõÁ#ΩhÄU¨ı?õ®Œ⁄ùˇg¶+˛Å∞WvfªzÊ∏∑6SÕU∂5/âè:=)«/±—ªÔz¨>t6˘†ÚêÓ©xµ;UF«ãùcYº±ï|qã,9‰L6{ÁËHÛÕ8˜u/¨¯MK“Î∫2≤ﬂd´ÒáÏŒÑŸäˇ.a$Ê ‰»sz<VçvPÒc8úBh§C{ñ+ÿÈ\—Ô%ÊZ3Ó™!ú#›w§.ÀI—„[Âx∫Ñ.≈Ωﬂ2t¡õ¥íõ !ÅDa≥ÂYW|j)Mí%ŒA¡É≥ˇ¯ê°¨ÎUÒo¨µ;ﬂ
l”…¡€uù>	Í8m|å’˜≥!ÙõæØËf”#ïç/Ø∂Vó5Y÷ù¸∞ûMEÓ¬∂RîÖèCâÓﬂg◊É'‰:˘@w)'é¨tËq-µ–¿KíîÕ‚ï‚!{Öá√}}íok±ép√îç›≤ﬁ)‡NS∞Âµ°$Ì›xßùqó_ñU"Õf=°ô;,(¯c"üû@	A*4ï€vßúª©6Ub˚ä2®äÅ4%ˆ`HF&ÕAπnp7Cé'ª6⁄˚ˇÓ÷öË2, H?¸áﬁ_•Æ˝œ≠b'ÇO©ù¸óˇá˛;ˇ/ê¨˘d∂Œ∫¯¸ñ ≠ü™ıÓbPnì+äÀBÍ˝›Â˚©“.‹ˆ_róœå>ÿ“y˘Ã¶¯ÌHﬂ+ˆkÇﬁØˇ.ÆhÃˇÂ&ﬁû}m‰$ŸGœÄ™ÿIzå:·—+≤*Üz
˚oÂπ_6d‡Õ◊√3geÕııt™‘ã¿|ß$IQ∫ÂkXÉÀ_~π∆≈óÈ÷:cµ ¨‹>Æ™›°◊À≠.R zÈ)ﬁ<ü£“UÃyC- ¸`•åOÔ2áeMç)∏èˇ•W˝&C¬£$á¨/Œ¯N”´}ú∞î{[bù-X&˘∞+«-”’OÉÊlÚÛ∆È_}càÔï#ßﬂ≠ˆ-Ω›l‚ êﬁ∞Ü•˝E&±ØY|]§Ω®.÷≤ø©ú?gGÕ‰,˚JÎÁÂ˘ú@ù)•Í¯Æ˚o¨&π	‹Kfø—€Ï–™trÈù©Ú√ãé÷ùæJEî&såùø2“Y◊ñ)Ì˜ãN ^ilV„/øéˇ'Ò´[e∂¿Ä¸ﬂR/ıØ}¿¶Vá¨5ÁyPLTøˆ÷◊Óká∞|˝Å@W˛-ÀƒÏ∫Aûq«†ØÔipÉ"vtˆµJ9„j‹π»îaæ©ÂøßLxTÄ´Ø≈∆ ]≈G±yÃøW±Gë√î÷π´Ï„“« fD¸Ù˜Ê´ÏKuí?˚õ„≠D_’'+ˇ˛Â:Ø˜5√˛ÈÎ.==Ó¸bu†‚œåU^õ∏ü·,OfØ Òz∑]h≥ï%Põ¶á´ÿä∫∑q§Ù8‘v	}È‡¥p˛Î˙ﬁ}s.$¸∏’<tÍÙx™Á∏®¨¨Òä!ƒJ¡~ËœqWJø$)Ô‹N—´ÑWNvË˙M®–û⁄’$ï˚,€Zã‰‰gﬁø€ÈkAõÒ€5’Øù¨Ö¶gÂ‘q<›“¯¯;Áéüã~†≠˘◊óÖ?Ê1w{ß·«A‹’5qÙ1 oéoπ?ºÂ¶›ÂÛ∂¶,Ô–EÎé}Ôo8vWföóãÊµÕôﬁ∂yU≥˝®vBÏëÀK7ˆ∆üe,≠i≠ñ/;mÚØÔP:gŒ$º˛—æ›«ﬁÕdŒÉV$1Òª¯œYxΩÃŸ◊˜ÌÄ6¶_\¯ÒÒ1'Á∆x∂K/∑Hëuú7œœÒxÌçy^ì&t)≈kü/†=Ø;˙≤œ®{„©“s–ΩÊˇ‹p8∞ôö´ƒŒ–ÔX0°"xwı∏ ÕƒÔ6?zµ˝m’ÈPw=„˚ÉL”µ)¥%*ÒH¢7bÆúgÖ{AÂ$õa+èÎs˘[ı≥◊ÃËVÆ˛4∆iÙﬂ≤Õw¡ˆ≤s«àıJøÕDUø}ﬂÔ'¿Ú∆Òm¡IÏΩƒiÛ–Geàë¬ˆi∂ÀÅwÑÓZúyıõ¢Óà+®ıù1%¿öe'Ö¡l˜pÙ	•∑oæs:–∏øíOo”uÓ´Ωü˝ÿÀ…‚än[^ 7	àóº ƒÕÔ™Ä%’’Âöoˆ2¸¡W˚Á≈CÆl™Óî†ïlçπyØjéKÈˇ»Œ˚˝ï>|yí5∆È‹|Êx'&i (p,•™L≤x~§&?•™	‡®ﬁh∞f—y7s”0÷Ìw∑ÿ√ ´.›·"1‹~∏“’:O}…¿KWÃ∑Çnàµ∏'Ù:|“∞Ú¨PÓ=Û‚¶•Z;•ëøfYò—4«⁄#ı#,¨•ÓéPaUﬂqÖU‹p(tüu@≥ôuRÊ≈˝Ôu'∏|ﬂ4ò•Ú}aØ›—e Ò~å˝æ_"ñóÃûœ-Ò⁄√J¢¥nÑ%â¯Ì]V¸„‡ÃVâ¢ÜóÖa’+ô«Ω}=ΩH˜
u∫Ûr∑¡˜Éõˇ +Á’ÊQsßØ;q$∏ä;ùúîÆ›yE˜SõQE‚È÷Ω$÷ñπnS‚c”qSËœu	R—pï≠FŒJÑ§OÔvÉ	œÄ<hÆç®|Õ“Pøéø»˝¯]⁄‰≈jÄ—Œ@Pkô∆J⁄#ùà‹∫JgF˙õÇõ¿’‡∑XrÊ”&≈Ôuw˜3ä≤˛q=Üπj‚Î¥—G/…gP0a_Ü™’º†=t…úbúˆ¡û§—<œñ@©q5ø4%Mÿ[€¸Å‰M%p˛¶ÜFÈw˘◊
⁄4“æE≠îøt«∞s(¨∫˝ÌÁ\ÇtÈÆv⁄NÂvyPºá[{…Õá@xíËöê+·“]‹{◊.≤OÆ¯¸í=ëtâõ˝Ω‰“$P@‹À…Ö¯>ÓÔ(Ÿ`î˘Î÷U<™“}õy¥¯¶ë◊âozf´∫y´B@ÿb∫Ã·„N°î