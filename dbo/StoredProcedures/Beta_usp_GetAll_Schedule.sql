  
  
CREATE PROCEDURE [Beta_usp_GetAll_Schedule]  
 -- =============================================  
 -- Author  : HARESH KYADA  
 -- Create date : 07-10-2016  
 -- Description : Get All SCHEDULE  
 --Parameters : Exec [usp_GetAll_Schedule]   

--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo. UpdatedDate           UpdatedBy             Description    
--1.	14-April-2025		  Shailesh Desai		Added paging logic in SP
 -- =============================================  
 @PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(200) = NULL  
 ,@OrderBy VARCHAR(50) = 'ScheduleName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
   BEGIN  
    SELECT @PageSize = Count(0)  
    FROM Schedule WITH (NOLOCK)  
   END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT Sj.ScheduleId, ScheduleName, ScheduleType, StartDate, EndDate, StartHour, StartMin, EveryHour, EveryMinute, WeekOfMonth, RepeatDays, RepeatWeeks   
   ,JobId,JobName,CommandText,LastRunTime,LastStatus   
   ,COUNT(0) OVER () AS TotalCount 
   FROM Schedule S  
    inner join ScheduleJob SJ on sj.ScheduleId=s.ScheduleId  
	WHERE (  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND ScheduleName LIKE '%' + @SearchString + '%'  
    )  
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    )  
	ORDER BY CASE   
    WHEN @OrderBy = 'ScheduleName'  
     AND @SortBy = 0  
     THEN ScheduleName  
    END ASC 
	,CASE   
    WHEN @OrderBy = 'ScheduleName'  
     AND @SortBy = 1  
     THEN ScheduleName  
    END DESC  Offset @firstRecord rows  

	FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  

 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

