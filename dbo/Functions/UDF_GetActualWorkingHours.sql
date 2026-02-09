CREATE FUNCTION dbo.UDF_GetActualWorkingHours  
(  
    @StartDate DATETIME ='2025-05-01' ,  
    @EndDate DATETIME =  '2025-05-26'  
)  
RETURNS INT  
AS  
BEGIN  
    DECLARE @TotalWorkingHours INT = 0  
  
    -- Normalize to date-only (remove time for counting full days)  
    DECLARE @CurrentDate DATE = CAST(@StartDate AS DATE)  
    DECLARE @EndDateOnly DATE = CAST(@EndDate AS DATE)  
 DECLARE @Days int  = 0   
  
    WHILE @CurrentDate < @EndDateOnly  
    BEGIN  
        IF DATENAME(WEEKDAY, @CurrentDate) NOT IN ('Saturday', 'Sunday')  
        BEGIN  
   SET @Days += 1  
        END  
  
        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate)  
    END  
 set @TotalWorkingHours = @Days * 9     
    return @TotalWorkingHours     
END

GO

