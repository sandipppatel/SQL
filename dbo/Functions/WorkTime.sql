CREATE FUNCTION [dbo].[WorkTime]
(
	@starttime datetime
	, @endtime datetime
)
RETURNS INT
as 
BEGIN

   declare @minutes int
   declare @zeroDate datetime = '1900-01-01 00:00:00.000',
        @businessOpen datetime = '1900-01-01 08:30:00.000',
        @businessClose datetime = '1900-01-01 17:30:00.000'

   ;with cte_dates as 
   ( select  starttime, endtime
            ,case when datepart(hour,starttime) < 9  then dateadd(hour,9,dateadd(day,datediff(day,0,starttime),0)) 
                  when datepart(hour,starttime) >= 17 then dateadd(hour,9,dateadd(day,datediff(day,0,starttime + 1),0))
                  else starttime
             end as calc_starttime
            ,case when datepart(hour,endtime) < 9  then dateadd(hour,9,dateadd(day,datediff(day,0,endtime),0)) 
                  when datepart(hour,endtime) >= 17 then dateadd(hour,17,dateadd(day,datediff(day,0,endtime),0))
                  when datediff(day,starttime, endtime) > 0 then dateadd(hour,17,dateadd(day,datediff(day,0,starttime),0))
                  else endtime
             end as calc_endtime
            ,datename(dw,starttime) as dow
            ,dateadd(day,datediff(day,0,starttime),0) as startdate
            ,dateadd(day,datediff(day,0,endtime),0) as enddate
     from    (select @starttime as starttime, @endtime as endtime) a
     union all
     select  starttime, endtime
            ,dateadd(hour,9,dateadd(day,datediff(day,0,calc_starttime + 1),0))
            ,case when startdate+1 = enddate then endtime
                  else dateadd(hour,17,dateadd(day,datediff(day,0,calc_starttime + 1),0))
             end
            ,datename(dw,calc_starttime+1), startdate + 1, enddate  
     from   cte_dates
     where  startdate + 1 <= enddate
   )
   select @minutes = sum(case when dow in ('saturday','sunday') then 0 else datediff(minute,calc_starttime,calc_endtime) end) 
   from cte_dates D

   RETURN (@minutes)

END

GO

