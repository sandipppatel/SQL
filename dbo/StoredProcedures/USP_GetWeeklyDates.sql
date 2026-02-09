CREATE PROCEDURE [USP_GetWeeklyDates]       
-- --=============================================      
-- --Author  : SANDIP PATEL       
-- --Create date : 09-11-2016      
-- --Description : Get Week Wise Date range      
-- --Parameters : Exec USP_GetWeeklyDates 2026 , 23      
  /*----------------------------------------------------------------------------------------------------    
 Update History :-    
 ----------------------------------------------------------------------------------------------------    
 SrNo.      UpdatedDate              UpdatedBy                  Description    
 1.         22-Jan-2026            Ravisha                    Add date check as future weeks should not be shown    
 ----------------------------------------------------------------------------------------------------    
 */    
 --=============================================      
   @Year int = 0,      
   @ClientID int = 0      
      
AS      
BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;      
      
    Declare @SNo int = 0 , @ENo int = 6, @DayName Varchar(15) = ''      
    SET @DayName = (SELECT DayName FROM DBO.UDF_GetClientStartWeekDays(@ClientID) WHERE ID  = 1)      
 DECLARE @Today DATE = CAST(GETDATE() AS DATE);    
    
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
      
--SELECT       
--DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, + STR(@Year)+'-01-01')), @SNo) as StartDate,      
--DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@Year)+'-01-01')), @ENo) as EndDate      
--from       
--(select distinct number from master.dbo.spt_values      
--where name is null      
--) n      
--where CAST(dateadd(wk, number, STR(@Year)+'-01-01') AS DATE) <  CAST(STR(@Year)+'-12-31' AS DATE)      
      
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
     Convert(varchar(12), StartDate , 107) +SPACE(1)+'-'+SPACE(1)+ Convert(varchar(12), EndDate , 107) WeekDates,      
     CAST(LTRIM(STR(CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2       
         THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as INT) as QBTWeekNo,      
       LTRIM(STR(Year(StartDate))) +'-'+       
         UPPER(CAST(DATENAME(mm,StartDate) as varchar(3))) +'-'+   LTRIM(STR(      
         CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate),0))) < 2       
         THEN datepart(wk,StartDate) ELSE datepart(wk,StartDate) END)) as WeekName      
     from   CTE WHERE (Year(StartDate) = @Year OR Year(EndDate) = @Year)  
     AND StartDate <= @Today;     
  SET NOCOUNT OFF;       
       
   END TRY      
         BEGIN CATCH      
   --ROLLBACK  TRANSACTION      
             EXEC dbo.Usperrorhandling;      
         END CATCH;      
END;

GO

