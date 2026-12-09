//+------------------------------------------------------------------+
//|                                                     SwapMon      |
//|                                                   Lowphat © 2006 |
//|                                        Format hijacked from cja  |
//+------------------------------------------------------------------+
#property copyright "Lowphat © 2006"
#property link      "mystikvgv@yahoo.com (mail only)"
#property indicator_separate_window
double    swaplong,swapshort;
int spread;
int init(){
IndicatorShortName("Stat Monitor ("+Symbol()+")");

return(0);}
int deinit(){return(0);}

int start()
  {
spread=MarketInfo(Symbol(),13);
swaplong=NormalizeDouble(MarketInfo(Symbol(),18),2);
swapshort=NormalizeDouble(MarketInfo(Symbol(),19),2);

        ObjectCreate("Stat Monitor1", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor1","Current Spread:", 14, "Arial Bold", CadetBlue);
        ObjectSet("Stat Monitor1", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor1", OBJPROP_XDISTANCE, 150);
        ObjectSet("Stat Monitor1", OBJPROP_YDISTANCE, 2);
        
        ObjectCreate("Stat Monitor2", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor2",DoubleToStr(spread ,0),14, "Arial Bold", CadetBlue);
        ObjectSet("Stat Monitor2", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor2", OBJPROP_XDISTANCE, 295);
        ObjectSet("Stat Monitor2", OBJPROP_YDISTANCE, 2);
        
        ObjectCreate("Stat Monitor3", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor3","Buy Swap:", 14, "Arial Bold", Lime);
        ObjectSet("Stat Monitor3", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor3", OBJPROP_XDISTANCE, 350);
        ObjectSet("Stat Monitor3", OBJPROP_YDISTANCE, 2);
        
        ObjectCreate("Stat Monitor4", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor4",DoubleToStr( swaplong ,2),14, "Arial Bold", Lime);
        ObjectSet("Stat Monitor4", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor4", OBJPROP_XDISTANCE, 450);
        ObjectSet("Stat Monitor4", OBJPROP_YDISTANCE, 2);
        
        ObjectCreate("Stat Monitor5", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor5","Sell Swap:", 14, "Arial Bold", Red);
        ObjectSet("Stat Monitor5", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor5", OBJPROP_XDISTANCE, 550);
        ObjectSet("Stat Monitor5", OBJPROP_YDISTANCE, 2);
        
        ObjectCreate("Stat Monitor6", OBJ_LABEL, WindowFind("Stat Monitor ("+Symbol()+")"), 0, 0);
        ObjectSetText("Stat Monitor6",DoubleToStr( swapshort ,2),14, "Arial Bold", Red);
        ObjectSet("Stat Monitor6", OBJPROP_CORNER, 0);
        ObjectSet("Stat Monitor6", OBJPROP_XDISTANCE, 650);
        ObjectSet("Stat Monitor6", OBJPROP_YDISTANCE, 2);
        

   return(0);
  }

