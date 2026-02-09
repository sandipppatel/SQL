
CREATE PROCEDURE [Beta_usp_GetWeeklyDates] 
-- --=============================================
--	--Author		: SANDIP PATEL 
--	--Create date	: 09-11-2016
--	--Description	: Get Week Wise Date range
--	--Parameters	: Exec USP_GetWeeklyDates 2017
---- --=============================================
--DECLARE
	@Year int = 2017
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;


			;WITH CTE
				 AS (
						SELECT 
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, + STR(@Year)+'-01-01')), 0) as StartDate,
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@Year)+'-01-01')), 6) as EndDate
						from 
							(select distinct number from master.dbo.spt_values
							 where name is null
							) n
						where dateadd(wk, number, STR(@Year)+'-01-01') <= STR(@Year)+'-12-31'
					)
				Select 
					SrNo = ROW_NUMBER() Over(Order by StartDate),
					Convert(varchar(6), StartDate , 107) +SPACE(1)+'-'+SPACE(1)+ Convert(varchar(6), EndDate , 107) WeekDates,
					CAST(LTRIM(STR(CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2 
									THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as INT) as QBTWeekNo,
					  LTRIM(STR(Year(StartDate))) +'-'+ 
									UPPER(CAST(DATENAME(mm,StartDate) as varchar(3))) +'-'+   LTRIM(STR(
									CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2 
									THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as WeekName
				 from   CTE WHERE Year(StartDate) = @Year

		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

