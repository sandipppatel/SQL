CREATE FUNCTION [dbo].[Udf_GetBusinessDaysBeforeFromDate] 
-- =============================================
-- Author:	SWETA RANA
-- Create date: 30/4/2019
-- Description:	Function returns the date for 20 buisness days from todays date removing weekends
-- =============================================
(
	@fromDate datetime,
	@daysToAdd int
)
RETURNS Varchar(100)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @Saturday int
	DECLARE @StartDate Varchar(100)

;WITH Numbers as (
    select 0 as n union all select 1 union all select 2 union all select 3 union all select 4
), Split as (
    select @DaysToAdd%5 as PartialDays,@DaysToAdd/5 as WeeksToAdd
), WeekendCheck as (
    select WeeksToAdd,PartialDays,MAX(CASE WHEN DATEPART(weekday,DATEADD(day,n.n,@fromDate))=@Saturday THEN 1 ELSE 0 END) as HitWeekend
    from
    Split t
        left join
    Numbers n
        on
            t.PartialDays >= n.n
group by WeeksToAdd,PartialDays
)

select @StartDate= DATEADD(day,-(WeeksToAdd*7+PartialDays+CASE WHEN HitWeekend=1 THEN 2 ELSE 0 END),@fromDate)
from WeekendCheck

	-- Return the result of the function
	RETURN @StartDate

END

GO

