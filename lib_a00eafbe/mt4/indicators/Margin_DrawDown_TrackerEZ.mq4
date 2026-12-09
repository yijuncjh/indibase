//+------------------------------------------------------------------+
//|                                      Margin_DrawDown_Tracker.mq4 |
//|                                    Copyright © 2007, P. Kubitzki |
//|                                              fxtogo4me@yahoo.com |
//+------------------------------------------------------------------+
#property copyright "Copyright © 2007, P. Kubitzki. All Rights Reserved"
#property link      "http://www.SecretsFromTheHeart.com"

double MaxAccountMargin = 0.0;
double MaxDrawDown = 0.0;
double MaxFloatingProfit = 0.0;
int AcctLeverage = 0;


int deinit()
  {

  return(0);
 }
  
int init()

   {
 
    return(0);
   }
 
 
  
//+------------------------------------------------------------------+
//| expert start function                                            |
//+------------------------------------------------------------------+
int start()
 
  {
       if( OrdersTotal() == 0)
         return;
       if (AccountMargin() > MaxAccountMargin)
           MaxAccountMargin = AccountMargin();
       if (AccountProfit() < MaxDrawDown)
           MaxDrawDown = AccountProfit();
       if (AccountProfit() > MaxFloatingProfit)
           MaxFloatingProfit = AccountProfit();
           AcctLeverage = AccountLeverage();
         
     Comment ("http://www.SecretsFromTheHeart.com","\nAccount Leverage is ",AcctLeverage,":1","   MaxFloatingProfit = ",MaxFloatingProfit,"\nMaxAccountMargin = ",MaxAccountMargin,"           MaxDrawdown = ",MaxDrawDown);
 
   return(0);
  }
  

//+------------------------------------------------------------------+


