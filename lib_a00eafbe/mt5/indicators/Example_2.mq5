//+------------------------------------------------------------------+
//|                                                    Example 2.mq5 |
//|                              Copyright 2011, Alexander Piechotta |
//|                                        http://www.metatraders.de |
//+------------------------------------------------------------------+
#property copyright "Copyright 2011, Alexander Piechotta"
#property link      "http://www.metatraders.de"
#property version   "1.00"

#include <MyComment.mqh>

MyComment AddComment;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   AddComment.SHOW_CurrentLocalTime=true;  // show CurrentLocalTime ON
   AddComment.SHOW_MQL5ProgramName=true;  // show MQL5ProgramName ON

//--- create timer
   EventSetTimer(1);

   return(0);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- destroy timer
   EventKillTimer();

  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {

  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   AddComment.SHOW_CurrentLocalTime=true;  // show CurrentLocalTime ON
   AddComment.SHOW_MQL5ProgramName=true;   // show MQL5ProgramName ON

   long p_handle=0;
   long handle=ChartNext(p_handle);

   while(handle!=-1)
     {
      p_handle=handle;

      AddComment.chartID=handle;
      AddComment.Add_MyComment("Comment on "+ChartSymbol(handle));
      handle=ChartNext(p_handle);
     }
  }
//+------------------------------------------------------------------+
