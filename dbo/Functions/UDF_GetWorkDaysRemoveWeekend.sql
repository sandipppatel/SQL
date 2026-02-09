CREATE FUNCTION [dbo].[UDF_GetWorkDaysRemoveWeekend]
 /*
    CREATED BY	 : SANDIP PATEL
    CREATED ON	 : 21/12/2017
    DESC		 : Get the Total working days from given start and end date. And it also remove sunday and saturday from passing date rang. Means excludes the weekend.
 */
(
    @StartDate DATETIME,
    @EndDate   DATETIME  
)
RETURNS INT
AS
BEGIN
    DECLARE @Swap DATETIME

    IF @StartDate IS NULL
        RETURN NULL

     IF @EndDate IS NULL
        SELECT @EndDate = @StartDate

     SELECT @StartDate = DATEADD(dd,DATEDIFF(dd,0,@StartDate), 0),
            @EndDate   = DATEADD(dd,DATEDIFF(dd,0,@EndDate)  , 0)

     IF @StartDate > @EndDate
        SELECT @Swap      = @EndDate,
               @EndDate   = @StartDate,
               @StartDate = @Swap

   
     RETURN (
        SELECT
      
        (DATEDIFF(dd,@StartDate, @EndDate)+1)
        
        -(DATEDIFF(wk,@StartDate, @EndDate)*2)
    
        -(CASE WHEN DATENAME(dw, @StartDate) = 'Sunday'
            THEN 1
            ELSE 0
        END)
       
        -(CASE WHEN DATENAME(dw, @EndDate) = 'Saturday'
            THEN 1
            ELSE 0
        END)
        )
    END

GO

