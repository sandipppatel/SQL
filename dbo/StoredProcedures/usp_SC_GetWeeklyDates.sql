

CREATE PROCEDURE [usp_SC_GetWeeklyDates] 
-- --=============================================
--	--Author		: Haresh Kyada
--	--Create date	: 04/17/2023
--	--Description	: Get Week Wise Date range
--	--Parameters	: Exec usp_SC_GetWeeklyDates 2017
---- --=============================================
--DECLARE
	@Year int = 2017,
	@ClientID INT=0
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;


			Declare @SNo int = 0 , @ENo int = 6, @DayName Varchar(15) = ''
				SET @DayName = (SELECT DayName FROM DBO.UDF_GetClientStartWeekDays(@ClientID) WHERE ID  = 1)

				IF 'Saturday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo - 2, @ENo = @ENo - 2
					END
				ELSE IF 'Sunday' = @DayName  -- @DayName
					BEGIN
					   SELECT @SNo = @SNo - 1, @ENo = @ENo - 1
					END 
				ELSE IF 'Monday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo, @ENo = @ENo
					END
				ELSE IF 'Tuesday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo + 1, @ENo = @ENo + 1
					END
				ELSE IF 'Wednesday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo + 2, @ENo = @ENo + 2
					END
				ELSE IF 'Thursday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo + 3, @ENo = @ENo + 3
					END
				ELSE IF 'Friday' = @DayName
					BEGIN
					   SELECT @SNo = @SNo + 4, @ENo = @ENo + 4
					END


			;WITH CTE
				 AS (
						SELECT 
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, + STR(@Year)+'-01-01')), @SNo) as StartDate,
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@Year)+'-01-01')), @ENo) as EndDate
						from 
							(select distinct number from master.dbo.spt_values
							 where name is null
							) n
						where dateadd(wk, number, STR(@Year)+'-01-01') <= STR(@Year)+'-12-31'
					)
				Select 
					SrNo = ROW_NUMBER() Over(Order by StartDate),
					Convert(varchar(6), StartDate , 107) +SPACE(1)+'-'+SPACE(1)+ Convert(varchar(6), EndDate , 107) WeekDate,
					CAST(LTRIM(STR(CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2 
									THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as INT) as WeekNo,
					  LTRIM(STR(Year(StartDate))) +'-'+ 
									UPPER(CAST(DATENAME(mm,StartDate) as varchar(3))) +'-'+   LTRIM(STR(
									CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2 
									THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as WeekName
				 from   CTE WHERE Year(StartDate) = @Year OR Year(EndDate) = @Year


		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

