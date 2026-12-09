//+------------------------------------------------------------------+
//|                                                       Signal.mq4 |
//|                                                     Yuriy Tokman |
//|                                            yuriytokman@gmail.com |
//+------------------------------------------------------------------+

//Функция торговых сигналов основана на показаниях индикатора CCI
//Добовляем функцию в советник #include <Signal.mqh>
//Условие if(GetSignal()==1) для покупки
//Условие if(GetSignal()==-1) для продажи
  
#property copyright "Yuriy Tokman"
#property link      "yuriytokman@gmail.com"
 
extern int periodCCI = 55;//Период усреднения для вычисления индикатора.
extern int applied_price = 0;//Используемая цена. Может быть любой из ценовых констант.
extern int shift = 0;//сдвиг относительно текущего бара на указанное количество периодов назад
extern int CCI_High = 100;
extern int CCI_Low = 100;

//+------------------------------------------------------------------+
//| My function                                                      |
//+------------------------------------------------------------------+
 int GetSignal()
   {
    double CCICurrent=iCCI(NULL,0,periodCCI,applied_price,shift);
    double CCIPrevious=iCCI(NULL,0,periodCCI,applied_price,shift+1);
    
    int vSignal = 0;
    if(CCICurrent<-CCI_Low && CCIPrevious>-CCI_Low)vSignal = 1;//up 
    else
    if(CCICurrent>CCI_High && CCIPrevious<CCI_High) vSignal =-1;//down

    
    return (vSignal);
   } 
//+------------------------------------------------------------------+