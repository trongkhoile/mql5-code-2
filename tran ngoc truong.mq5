//+------------------------------------------------------------------+
//|                                            check_khoang_cach.mq5 |
//|                                  Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#include <Trade\Trade.mqh>
CTrade trade;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
input int khoangcach=50;
int OnInit()
  {
//---

//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---

  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
   check_sl();
   if(CountOrders("OP_BUY",0)>=2)
     {
      if(MathAbs(get_last_price(ORDER_TYPE_BUY)-get_second_last_price(ORDER_TYPE_BUY))< khoangcach/10)
         close_last_order(ORDER_TYPE_BUY);
     }

   if(CountOrders("OP_SELL",0)>=2)
     {
      if(MathAbs(get_last_price(ORDER_TYPE_SELL)-get_second_last_price(ORDER_TYPE_SELL))< khoangcach/10)
         close_last_order(ORDER_TYPE_SELL);
     }
  }
//+------------------------------------------------------------------+
int CountOrders(string type, int magicc)
  {
   int count = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {

      string position_symbol=PositionGetSymbol(i);
      if(PositionGetInteger(POSITION_MAGIC)== magicc && position_symbol == _Symbol)
        {
         if(type=="All")
            count ++;
         if(type=="AllLimitStop" && PositionGetInteger(POSITION_TYPE)>1)
            count ++;
         if(type=="OP_BUY" && PositionGetInteger(POSITION_TYPE)==0)
            count ++;
         if(type=="OP_SELL" && PositionGetInteger(POSITION_TYPE)==1)
            count ++;
         if(type=="OP_BUYLIMIT" && PositionGetInteger(POSITION_TYPE)==2)
            count ++;
         if(type=="OP_SELLLIMIT" && PositionGetInteger(POSITION_TYPE)==3)
            count ++;
         if(type=="OP_BUYSTOP" && PositionGetInteger(POSITION_TYPE)==4)
            count ++;
         if(type=="OP_SELLSTOP" && PositionGetInteger(POSITION_TYPE)==5)
            count ++;
         if(type=="OP_BUYSELL" && PositionGetInteger(POSITION_TYPE)>=0 && PositionGetInteger(POSITION_TYPE)<=1)
            count ++;
        }
     }

   return count;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
double get_last_price(int type)
  {
   double GiaVaoLenh = 0;
   for(int i = PositionsTotal()-1; i >=0 ; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(position_symbol == _Symbol && PositionGetInteger(POSITION_MAGIC) == 0)
        {
         if(PositionGetInteger(POSITION_TYPE) == type)
            GiaVaoLenh = PositionGetDouble(POSITION_PRICE_OPEN);
         return GiaVaoLenh;
        }
     }

   return 0;
  }


//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
double get_second_last_price(int type)
  {
   double GiaVaoLenh = 0;
   bool found_first=false;
   for(int i = PositionsTotal()-1; i >=0 ; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(position_symbol == _Symbol && PositionGetInteger(POSITION_MAGIC) == 0)
        {
         if(PositionGetInteger(POSITION_TYPE) == type)
            if(found_first)
              {
               GiaVaoLenh = PositionGetDouble(POSITION_PRICE_OPEN);
               return GiaVaoLenh;
              }
            else
              {
               found_first=true;
              }
        }
     }

   return 0;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void close_last_order(int type)
  {

   for(int i = PositionsTotal()-1; i >=0 ; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(position_symbol == _Symbol && PositionGetInteger(POSITION_MAGIC) == 0)
        {
         if(PositionGetInteger(POSITION_TYPE) == type)
            trade.PositionClose(PositionGetTicket(i),-1);
         return;
        }
     }

  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void check_sl()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      string position_symbol=PositionGetSymbol(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol)
        {
         if(PositionGetDouble(POSITION_SL)==0 && TimeCurrent() > PositionGetInteger(POSITION_TIME) + 60)
           {
            trade.PositionClose(PositionGetTicket(i),-1);


           }


        }

     }
  }

//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
