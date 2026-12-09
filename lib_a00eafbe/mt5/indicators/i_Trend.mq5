//+------------------------------------------------------------------+
//|                                                      i_Trend.mq5 |
//|                                          Copyright 2012, Integer |
//|                          https://login.mql5.com/ru/users/Integer |
//+------------------------------------------------------------------+
#property copyright "Integer"
#property link "https://login.mql5.com/ru/users/Integer"
#property description ""
#property version   "1.00"

#property description "Expert rewritten from MQL4, author is unknown, published on mql4.com by Scriptor (http://www.mql4.com/ru/users/Scriptor), link - http://codebase.mql4.com/ru/1712"

#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   2
//--- plot Label1
#property indicator_label1  "Label1"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrLimeGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
//--- plot Label2
#property indicator_label2  "Label2"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

enum EBBLine{
   Base=BASE_LINE,
   Upper=UPPER_BAND,
   Lower=LOWER_BAND
};

input ENUM_APPLIED_PRICE               Price             =  PRICE_CLOSE;	/*Price*/               // type of price at which the calculated amount of price and Bollinger Bands
input int                              BBPeriod          =  20;	         /*BBPeriod*/            // BB period
input int                              BBShift           =  0;	            /*BBShift*/             // BB shift
input double                           BBDeviation       =  2;	            /*BBDeviation*/         // BB deviation
input ENUM_APPLIED_PRICE               BBPrice           =  PRICE_CLOSE;	/*BBPrice*/             // BB price
input EBBLine                          BBLine            =  BASE_LINE;     /*BBLine*/              // used line of the Bollinger Bands
input int                              BullsBearsPeriod  =  14;	         /*BullsBearsPeriod*/    // Bulls Bears Power period



//--- indicator buffers
double         Label1Buffer[];
double         Label2Buffer[];

double         BufBB[];
double         BufBu[];
double         BufBe[];
double         BufMA[];

int BBHand=INVALID_HANDLE;
int BullsHand=INVALID_HANDLE;
int BearsHand=INVALID_HANDLE;
int MAHand=INVALID_HANDLE;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit(){

   BBHand=iBands(NULL,PERIOD_CURRENT,BBPeriod,BBShift,BBDeviation,BBPrice);
   BullsHand=iBullsPower(NULL,PERIOD_CURRENT,BullsBearsPeriod);   
   BearsHand=iBearsPower(NULL,PERIOD_CURRENT,BullsBearsPeriod);   
   MAHand=iMA(NULL,PERIOD_CURRENT,1,0,0,Price);
   
   if(BBHand==INVALID_HANDLE || BullsHand==INVALID_HANDLE || BearsHand==INVALID_HANDLE || MAHand==INVALID_HANDLE){
      Alert("Failed to loading the indicator, try again");
      return(-1);
   }

//--- indicator buffers mapping
   SetIndexBuffer(0,Label1Buffer,INDICATOR_DATA);
   SetIndexBuffer(1,Label2Buffer,INDICATOR_DATA);
   SetIndexBuffer(2,BufBB,INDICATOR_CALCULATIONS);   
   SetIndexBuffer(3,BufBu,INDICATOR_CALCULATIONS);   
   SetIndexBuffer(4,BufBe,INDICATOR_CALCULATIONS);   
   SetIndexBuffer(5,BufMA,INDICATOR_CALCULATIONS); 
   
   PlotIndexSetInteger(0,PLOT_DRAW_BEGIN,BBPeriod+BBShift);
   PlotIndexSetInteger(1,PLOT_DRAW_BEGIN,BullsBearsPeriod);   
   
//---
   return(0);
  }
  
void OnInit(const int reason){  
   if(BBHand!=INVALID_HANDLE)IndicatorRelease(BBHand);
   if(BullsHand!=INVALID_HANDLE)IndicatorRelease(BullsHand);   
   if(BearsHand!=INVALID_HANDLE)IndicatorRelease(BearsHand);   
   if(MAHand!=INVALID_HANDLE)IndicatorRelease(MAHand);     
}
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate (const int rates_total,
                 const int prev_calculated,
                 const datetime & time[],
                 const double & open[],
                 const double & high[],
                 const double & low[],
                 const double & close[],
                 const long & tick_volume[],
                 const long & volume[],
                 const int & spread[]
               ){
   static bool error=true;
   int start;
      if(prev_calculated==0){
         error=true;
      }
      if(error){
         start=0;
         error=false;
      }
      else{
         start=prev_calculated-1;
      }
      if(
         CopyBuffer(BBHand,BBLine,0,rates_total-start,BufBB)==-1 ||
         CopyBuffer(BullsHand,0,0,rates_total-start,BufBu)==-1 ||
         CopyBuffer(BearsHand,0,0,rates_total-start,BufBe)==-1 ||
         CopyBuffer(MAHand,0,0,rates_total-start,BufMA)==-1
      ){
         error=true;
         return(0);
      }
      for(int i=start;i<rates_total;i++){
         Label1Buffer[i]=BufMA[i]-BufBB[i];
         Label2Buffer[i]=-(BufBe[i]+BufBu[i]);
      }
   return(rates_total);               
}

onst double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
//---- проверка количества баров на достаточность для расчета
   if(BarsCalculated(MA_Handle)<rates_total
      || BarsCalculated(BB_Handle)<rates_total
      || rates_total<min_rates_total)
      return(RESET);
//---- объявление переменных с плавающей точкой  
   double price,MA[],BB[];
//---- объявление целочисленных переменных
   int limit,to_copy;
//---- расчет стартового номера limit для цикла пересчета баров
   if(prev_calculated>rates_total || prev_calculated<=0)// проверка на первый старт расчета индикатора
      limit=rates_total-min_rates_total-1;  // стартовый номер для расчета всех баров
   else limit=rates_total-prev_calculated;  // стартовый номер для расчета только новых баров
//---- индексация элементов в массивах как в таймсериях  
   ArraySetAsSeries(BB,true);
   ArraySetAsSeries(MA,true);
   ArraySetAsSeries(low,true);
   ArraySetAsSeries(high,true);
   ArraySetAsSeries(open,true);
   ArraySetAsSeries(close,true);
//----
   to_copy=limit+1;
//---- копируем вновь появившиеся данные в массивы
   if(CopyBuffer(MA_Handle,0,0,to_copy,MA)<=0) return(RESET);
   if(CopyBuffer(BB_Handle,int(BBMode),0,to_copy,BB)<=0) return(RESET);
//---- основной цикл расчета индикатора
   for(int bar=limit; bar>=0 && !IsStopped(); bar--)
     {
      price=PriceSeries(Price_Type,bar,open,low,high,close);
      ExtABuffer[bar]=price-BB[bar];
      ExtBBuffer[bar]=-(low[bar]+high[bar]-2*MA[bar]);
     }
//----    
   return(rates_total);
  }
//+------------------------------------------------------------------+   
//| Получение значения ценовой таймсерии                             |
//+------------------------------------------------------------------+ 
double PriceSeries(uint applied_price,// ценовая константа
                   uint   bar,        // индекс сдвига относительно текущего бара на указанное количество периодов назад или вперед
                   const double &Open[],
                   const double &Low[],
                   const double &High[],
                   const double &Close[])
  {
//----
   switch(applied_price)
     {
      //---- ценовые константы из перечисления ENUM_APPLIED_PRICE
      case  PRICE_CLOSE: return(Close[bar]);
      case  PRICE_OPEN: return(Open [bar]);
      case  PRICE_HIGH: return(High [bar]);
      case  PRICE_LOW: return(Low[bar]);
      case  PRICE_MEDIAN: return((High[bar]+Low[bar])/2.0);
      case  PRICE_TYPICAL: return((Close[bar]+High[bar]+Low[bar])/3.0);
      case  PRICE_WEIGHTED: return((2*Close[bar]+High[bar]+Low[bar])/4.0);
      //----                            
      case  8: return((Open[bar] + Close[bar])/2.0);
      case  9: return((Open[bar] + Close[bar] + High[bar] + Low[bar])/4.0);
      //----                                
      case 10:
        {
         if(Close[bar]>Open[bar])return(High[bar]);
         else
           {
            if(Close[bar]<Open[bar])
               return(Low[bar]);
            else return(Close[bar]);
           }
        }
      //----         
      case 11:
        {
         if(Close[bar]>Open[bar])return((High[bar]+Close[bar])/2.0);
         else
           {
            if(Close[bar]<Open[bar])
               return((Low[bar]+Close[bar])/2.0);
            else return(Close[bar]);
           }
         break;
        }
      //----         
      case 12:
        {
         double res=High[bar]+Low[bar]+Close[bar];

         if(Close[bar]<Open[bar]) res=(res+Low[bar])/2;
         if(Close[bar]>Open[bar]) res=(res+High[bar])/2;
         if(Close[bar]==Open[bar]) res=(res+Close[bar])/2;
         return(((res-Low[bar])+(res-High[bar]))/2);
        }
      //----
      default: return(Close[bar]);
     }
//----
//return(0);
  }
//+------------------------------------------------------------------+
