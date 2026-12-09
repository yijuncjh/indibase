
#define SIGNAL_NONE 0
#define SIGNAL_BUY   1
#define SIGNAL_SELL  2
#define SIGNAL_CLOSEBUY 3
#define SIGNAL_CLOSESELL 4

#property copyright "Matt Edmonds"

extern int MagicNumber = 0;
extern bool SignalMail = False;
extern bool EachTickMode = True;
extern double Lots = 0.1;
extern int Slippage = 3;
extern bool StopLossMode = True;
extern int StopLoss = 60;
extern bool TakeProfitMode = True;
extern int TakeProfit = 100;
extern bool TrailingStopMode = True;
extern int TrailingStop = 30;
extern bool UseProfitLockStop=true;
extern int ProfitLockTriggerLevel=20; //Lock kicks in when 20 pip in profit
extern int ProfitLockStopLevel=3; //How many pips in profit to place the profitlock, may also be 1 or probably also 0 if you want.
extern bool UseHourTrade = True;
extern int  FromHourTrade = 17;
extern int  ToHourTrade = 10;
extern bool RequiredStochLevelSell = True;
extern int StochSell = 40;
extern bool RequiredStochLevelBuy = True;
extern int StochBuy = 60;
extern int stochShort = 1;
extern int stochMed = 20;
extern int stochLong = 50;
extern int ShortStochSellEntry = 80;
extern int ShortStochBuyEntry = 20;
extern bool MaxStochDiffMedvsLong = True;
extern int MaxStochDifference = 8;
extern bool AdditionalTimeFilter = False;
extern int hour = 18;
extern int EMAPeriod = 40;
extern string EACommentName = "Gods Gift EA";



int BarCount;
int Current;
bool TickCheck = False;
//+------------------------------------------------------------------+
//| expert initialization function                                   |
//+------------------------------------------------------------------+
int init() {
   if(MagicNumber==0){
      if (Symbol()=="AUDCADm" || Symbol()=="AUDCAD") {MagicNumber=369001;}
      if (Symbol()=="AUDJPYm" || Symbol()=="AUDJPY") {MagicNumber=369002;}
      if (Symbol()=="AUDNZDm" || Symbol()=="AUDNZD") {MagicNumber=369003;}
      if (Symbol()=="AUDUSDm" || Symbol()=="AUDUSD") {MagicNumber=369004;}
      if (Symbol()=="CHFJPYm" || Symbol()=="CHFJPY") {MagicNumber=369005;}
      if (Symbol()=="EURAUDm" || Symbol()=="EURAUD") {MagicNumber=369006;}
      if (Symbol()=="EURCADm" || Symbol()=="EURCAD") {MagicNumber=369007;}
      if (Symbol()=="EURCHFm" || Symbol()=="EURCHF") {MagicNumber=369008;}
      if (Symbol()=="EURGBPm" || Symbol()=="EURGBP") {MagicNumber=369009;}
      if (Symbol()=="EURJPYm" || Symbol()=="EURJPY") {MagicNumber=369010;}
      if (Symbol()=="EURUSDm" || Symbol()=="EURUSD") {MagicNumber=369011;}
      if (Symbol()=="GBPCHFm" || Symbol()=="GBPCHF") {MagicNumber=369012;}   
      if (Symbol()=="GBPJPYm" || Symbol()=="GBPJPY") {MagicNumber=369013;}
      if (Symbol()=="GBPUSDm" || Symbol()=="GBPUSD") {MagicNumber=369014;}
      if (Symbol()=="NZDJPYm" || Symbol()=="NZDJPY") {MagicNumber=369015;}
      if (Symbol()=="NZDUSDm" || Symbol()=="NZDUSD") {MagicNumber=369016;}
      if (Symbol()=="USDCHFm" || Symbol()=="USDCHF") {MagicNumber=369017;}
      if (Symbol()=="USDJPYm" || Symbol()=="USDJPY") {MagicNumber=369018;}
      if (Symbol()=="USDCADm" || Symbol()=="USDCAD") {MagicNumber=369019;}
   }
   if (MagicNumber==0) {MagicNumber=369999;}  


   BarCount = Bars;

   if (EachTickMode) Current = 0; else Current = 1;

   return(0);
}
//+------------------------------------------------------------------+
//| expert deinitialization function                                 |
//+------------------------------------------------------------------+
int deinit() {
   return(0);
}
//+------------------------------------------------------------------+
//| expert start function                                            |
//+------------------------------------------------------------------+
int start() {
if (UseHourTrade){
      if (!(Hour()>=FromHourTrade && Hour()<=ToHourTrade)) {
         Comment("Time for trade has not come else!");
     
         
   }  
   }
   int Order = SIGNAL_NONE;
   int Total, Ticket;
   double StopLossLevel, TakeProfitLevel;



   if (EachTickMode && Bars != BarCount) TickCheck = False;
   Total = OrdersTotal();
   Order = SIGNAL_NONE;

   //+------------------------------------------------------------------+
   //| Variable Begin                                                   |
   //+------------------------------------------------------------------+

double Var1 = iStochastic(NULL, 0, stochShort, 1, 3, MODE_SMA, 0, MODE_MAIN, Current + 0);
double Var2 = iStochastic(NULL, 0, stochShort, 1, 3, MODE_SMA, 0, MODE_MAIN, Current + 1);
double Var3 = iStochastic(NULL, 0, stochMed, 1, 3, MODE_SMA, 0, MODE_MAIN, Current + 0);
double Var4 = iStochastic(NULL, 0, stochMed, 1, 3, MODE_SMA, 0, MODE_MAIN, Current + 1);
double Var5 = iStochastic(NULL, 0, stochLong, 1, 3, MODE_SMA, 0, MODE_MAIN, Current + 0);

double Buy1_1 =  Var3 ;
double Buy1_2 = StochBuy;
double Buy2_1 =  Var1;
double Buy2_2 = ShortStochBuyEntry;
double Buy3_1 =  Var2  -  Var1 ;
double Buy3_2 =  Var4  -  Var3 ;
double Buy4_1 =   Var3 - MaxStochDifference;
double Buy4_2 =  Var5 ;
double Buy5_1 = iMA(NULL, 0, EMAPeriod, 0, MODE_EMA, PRICE_CLOSE, Current + 0);
double Buy5_2 = iMA(NULL, 0, EMAPeriod, 0, MODE_EMA, PRICE_CLOSE, Current + 1);
double Buy6_1 = iClose(NULL, 0, Current + 0);
double Buy6_2 = iBands(NULL, 0, 20, 2, 0, PRICE_CLOSE, MODE_UPPER, Current + 0);
double Buy8_1 = iCustom(NULL, 0, "Keltner Channels", 0, Current + 0);
double Buy8_2 = iClose(NULL, 0, Current + 0);

double Sell1_1 =  Var1;
double Sell1_2 = ShortStochSellEntry;
double Sell2_1 =  Var3 ;
double Sell2_2 = StochSell;
double Sell3_1 =  Var2  -  Var1 ;
double Sell3_2 =  Var4  -  Var3 ;
double Sell4_1 =  Var3 + MaxStochDifference;
double Sell4_2 =  Var5 ;
double Sell5_1 = iMA(NULL, 0, EMAPeriod, 0, MODE_EMA, PRICE_CLOSE, Current + 0);
double Sell5_2 = iMA(NULL, 0, EMAPeriod, 0, MODE_EMA, PRICE_CLOSE, Current + 1);
double Sell6_1 = iClose(NULL, 0, Current + 0);
double Sell6_2 = iBands(NULL, 0, 20, 2, 0, PRICE_CLOSE, MODE_LOWER, Current + 0);
double Sell7_1 = iCustom(NULL, 0, "Keltner Channels", 2, Current + 0);
double Sell7_2 = iClose(NULL, 0, Current + 0);


double CloseBuy1_1 =  Var2;
double CloseBuy1_2 = 80;
double CloseBuy2_1 =  Var1 ;
double CloseBuy2_2 = 80;
double CloseBuy3_1 = iClose(NULL, 0, Current + 0);
double CloseBuy3_2 = iBands(NULL, 0, 20, 2, 0, PRICE_CLOSE, MODE_UPPER, Current + 0);

double CloseSell1_1 =  Var2;
double CloseSell1_2 = 20;
double CloseSell2_1 =  Var1 ;
double CloseSell2_2 = 20;
double CloseSell3_1 = iClose(NULL, 0, Current + 0);
double CloseSell3_2 = iBands(NULL, 0, 20, 2, 0, PRICE_CLOSE, MODE_LOWER, Current + 0);
   
   //+------------------------------------------------------------------+
   //| Variable End                                                     |
   //+------------------------------------------------------------------+

   //Check position
   bool IsTrade = False;

   for (int i = 0; i < Total; i ++) {
      OrderSelect(i, SELECT_BY_POS, MODE_TRADES);
      if(OrderType() <= OP_SELL &&  OrderSymbol() == Symbol() && OrderMagicNumber()==MagicNumber) {
         IsTrade = True;
         if(OrderType() == OP_BUY) {
            //Close
            //+------------------------------------------------------------------+
            //| Signal Begin(Exit Buy)                                           |
            //+------------------------------------------------------------------+

             if (CloseBuy1_1 > CloseBuy1_2 || CloseBuy2_1 > CloseBuy2_2) Order = SIGNAL_CLOSEBUY;


            //+------------------------------------------------------------------+
            //| Signal End(Exit Buy)                                             |
            //+------------------------------------------------------------------+

            if (Order == SIGNAL_CLOSEBUY && ((EachTickMode && !TickCheck) || (!EachTickMode && (Bars != BarCount)))) {
               OrderClose(OrderTicket(), OrderLots(), Bid, Slippage, MediumSeaGreen);
               if (SignalMail) SendMail("[Signal Alert]", "[" + Symbol() + "] " + DoubleToStr(Bid, Digits) + " Close Buy");
               if (!EachTickMode) BarCount = Bars;
               IsTrade = False;
               continue;
            }
            
            
            //+------------------------------------------------------------------+
            //| Profit lock                                                      |
            //+------------------------------------------------------------------+
            if ((UseProfitLockStop) && Bid >= OrderOpenPrice() + ProfitLockTriggerLevel*Point && OrderOpenPrice() > OrderStopLoss()){
               OrderModify(OrderTicket(), OrderOpenPrice(),OrderOpenPrice() + ProfitLockStopLevel * Point, OrderTakeProfit(), White);
            }

            
            
            //Trailing stop
            if(TrailingStopMode && TrailingStop > 0) {                 
               if(Bid - OrderOpenPrice() > Point * TrailingStop) {
                  if(OrderStopLoss() < Bid - Point * TrailingStop) {
                     OrderModify(OrderTicket(), OrderOpenPrice(), Bid - Point * TrailingStop, OrderTakeProfit(), 0, MediumSeaGreen);
                     if (!EachTickMode) BarCount = Bars;
                     continue;
                  }
               }
            }
         } else {
            //Close

            
            //+------------------------------------------------------------------+
            //| Signal Begin(Exit Sell)                                          |
            //+------------------------------------------------------------------+

             if (CloseSell1_1 < CloseSell1_2 || CloseSell2_1 < CloseSell2_2) Order = SIGNAL_CLOSESELL;


            //+------------------------------------------------------------------+
            //| Signal End(Exit Sell)                                            |
            //+------------------------------------------------------------------+

            if (Order == SIGNAL_CLOSESELL && ((EachTickMode && !TickCheck) || (!EachTickMode && (Bars != BarCount)))) {
               OrderClose(OrderTicket(), OrderLots(), Ask, Slippage, DarkOrange);
               if (SignalMail) SendMail("[Signal Alert]", "[" + Symbol() + "] " + DoubleToStr(Ask, Digits) + " Close Sell");
               if (!EachTickMode) BarCount = Bars;
               IsTrade = False;
               continue;
            }
            
            //+------------------------------------------------------------------+
            //| Profit lock                                                      |
            //+------------------------------------------------------------------+
            if ((UseProfitLockStop) && Ask <= OrderOpenPrice() - ProfitLockTriggerLevel*Point && OrderOpenPrice() < OrderStopLoss()){
            OrderModify(OrderTicket(),OrderOpenPrice(),OrderOpenPrice() - ProfitLockStopLevel * Point,OrderTakeProfit(), White);
            }
            
            //Trailing stop
            if(TrailingStopMode && TrailingStop > 0) {                 
               if((OrderOpenPrice() - Ask) > (Point * TrailingStop)) {
                  if((OrderStopLoss() > (Ask + Point * TrailingStop)) || (OrderStopLoss() == 0)) {
                     OrderModify(OrderTicket(), OrderOpenPrice(), Ask + Point * TrailingStop, OrderTakeProfit(), 0, DarkOrange);
                     if (!EachTickMode) BarCount = Bars;
                     continue;
                  }
               }
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Signal Begin(Entry)                                              |
   //+------------------------------------------------------------------+
bool canTrade;
   if (AdditionalTimeFilter)
      { if (Hour()<hour || Hour()>hour+1 )
              canTrade = true;
         else canTrade = false;
      }
      else canTrade = true;
      
   if (canTrade && Buy1_1 > Buy1_2 && Buy2_1 < Buy2_2 && Buy3_1 > Buy3_2 && Buy4_1 <= Buy4_2 && Buy5_1 > Buy5_2 && Buy6_1 < Buy6_2 && Buy8_1 > Buy8_2 && (Hour()>=FromHourTrade || Hour()<=ToHourTrade)) Order = SIGNAL_BUY;

   if (canTrade && Sell1_1 > Sell1_2 && Sell2_1 < Sell2_2 && Sell3_1 < Sell3_2 && Sell4_1 >= Sell4_2 && Sell5_1 < Sell5_2 && Sell6_1 > Sell6_2 && Sell7_1 < Sell7_2 &&(Hour()>=FromHourTrade || Hour()<=ToHourTrade)) Order = SIGNAL_SELL;


   //+------------------------------------------------------------------+
   //| Signal End                                                       |
   //+------------------------------------------------------------------+

   //Buy
   if (Order == SIGNAL_BUY && ((EachTickMode && !TickCheck) || (!EachTickMode && (Bars != BarCount)))) {
      if(!IsTrade) {
         //Check free margin
         if (AccountFreeMargin() < (1000 * Lots)) {
            Print("We have no money. Free Margin = ", AccountFreeMargin());
            return(0);
         }

         if (StopLossMode) StopLossLevel = Ask - StopLoss * Point; else StopLossLevel = 0.0;
         if (TakeProfitMode) TakeProfitLevel = Ask + TakeProfit * Point; else TakeProfitLevel = 0.0;

         Ticket = OrderSend(Symbol(), OP_BUY, Lots, Ask, Slippage, StopLossLevel, TakeProfitLevel, EACommentName + " Buy(" + MagicNumber + ")", MagicNumber, 0, DodgerBlue);
         if(Ticket > 0) {
            if (OrderSelect(Ticket, SELECT_BY_TICKET, MODE_TRADES)) {
				Print("BUY order opened : ", OrderOpenPrice());
                if (SignalMail) SendMail("[Signal Alert]", "[" + Symbol() + "] " + DoubleToStr(Ask, Digits) + " Open Buy");
			} else {
				Print("Error opening BUY order : ", GetLastError());
			}
         }
         if (EachTickMode) TickCheck = True;
         if (!EachTickMode) BarCount = Bars;
         return(0);
      }
   }

   //Sell
   if (Order == SIGNAL_SELL && ((EachTickMode && !TickCheck) || (!EachTickMode && (Bars != BarCount)))) {
      if(!IsTrade) {
         //Check free margin
         if (AccountFreeMargin() < (1000 * Lots)) {
            Print("We have no money. Free Margin = ", AccountFreeMargin());
            return(0);
         }

         if (StopLossMode) StopLossLevel = Bid + StopLoss * Point; else StopLossLevel = 0.0;
         if (TakeProfitMode) TakeProfitLevel = Bid - TakeProfit * Point; else TakeProfitLevel = 0.0;

         Ticket = OrderSend(Symbol(), OP_SELL, Lots, Bid, Slippage, StopLossLevel, TakeProfitLevel, EACommentName + " Sell(" + MagicNumber + ")", MagicNumber, 0, DeepPink);
         if(Ticket > 0) {
            if (OrderSelect(Ticket, SELECT_BY_TICKET, MODE_TRADES)) {
				Print("SELL order opened : ", OrderOpenPrice());
                if (SignalMail) SendMail("[Signal Alert]", "[" + Symbol() + "] " + DoubleToStr(Bid, Digits) + " Open Sell");
			} else {
				Print("Error opening SELL order : ", GetLastError());
			}
         }
         if (EachTickMode) TickCheck = True;
         if (!EachTickMode) BarCount = Bars;
         return(0);
      }
   }

   if (!EachTickMode) BarCount = Bars;

   return(0);
}
//+------------------------------------------------------------------+