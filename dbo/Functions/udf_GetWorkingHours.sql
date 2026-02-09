--/****** Object:  UserDefinedFunction [dbo].[udf_GetWorkingHours]    Script Date: 11-06-2024 12:42:10 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO
CREATE FUNCTION [dbo].[udf_GetWorkingHours]
-- =============================================
-- Author:		sandip patel
-- Create date: 10 jun 2020
-- Description:	Fetch the Working Hour only based on passing para date range.
/*
	Select [dbo].[udf_GetWorkingHours](
	'2023-07-21 17:28:54.290'   
	, '2023-07-24 10:33:30.587','1')
*/
-- =============================================
(
	@StartDate datetime,
	@EndDate Datetime,
	@Type Char
)
RETURNS INT
AS
BEGIN
	DECLARE
	--@StartDate DateTime = '2023-07-21 17:28:54.290' ----'1/6/2020 11:35 AM'  ,  
	--,@EndDate Datetime = '2023-07-24 10:33:30.587', ----'1/6/2020  6:06:07 PM',
	 @StartTime Time  = '08:30 AM'  ,  @EndTime Time  = '18:30 PM', @FDH INT  = 0 , @LDH INT  = 0, @Hr int  = 9, @Flag bit = 0;

	 DECLARE @StartDateNew Datetime = NULL , @EndDateNew Datetime = NULL, @RHrs INT = 0  ;

	 SELECT @StartDateNew = @StartDate , @EndDateNew = @EndDate; 

	--Select DATENAME(dw, @StartDate),  DATENAME(dw, @EndDate), DATEDIFF(DAY, @StartDate, @EndDate) 

	IF  (((DATENAME(dw, @StartDate) = 'Sunday' OR DATENAME(dw, @StartDate) = 'Saturday'  )
		AND  (DATENAME(dw, @EndDate) = 'Sunday' OR  DATENAME(dw, @EndDate) = 'Saturday'))
		AND DATEDIFF(DAY, @StartDate, @EndDate) < 2) OR  @StartDate > @EndDate
		BEGIN
			Return  DATEDIFF(HOUR, @StartDate, @EndDate)
		END



	IF (CAST(@StartDate as TIME ) between DATEADD(HH,-1, @StartTime) and DATEADD(HH,1, @EndTime)) AND (CAST(@StartDate AS DATE) != CAST(@EndDate AS DATE))
		AND (DATENAME(dw, @StartDate) != 'Sunday' AND DATENAME(dw, @StartDate) != 'Saturday'  )
		BEGIN
			SET @FDH = DATEDIFF(HOUR,  CAST(@StartDate as TIME ), @EndTime )	
			SET @StartDateNew =  DATEADD(day, 1, CAST(@StartDate as DATE)) 
			SET @Flag =1;
		END 

	IF (CAST(@EndDate as TIME ) between  DATEADD(HH,-1, @StartTime) and DATEADD(HH,1, @EndTime))  AND (CAST(@StartDate AS DATE) != CAST(@EndDate AS DATE))
		BEGIN
			SET @LDH = DATEDIFF(HOUR, @StartTime,  CAST(@EndDate as TIME ) )
			SET @EndDateNew =  CONVERT(date ,  @EndDate ) 
			SET @Flag =1;
		END


		 Select @StartDate = @StartDateNew , @EndDate = @EndDateNew ;

	--	 Select @StartDate , @EndDate , @Flag ,@FDH, @LDH,
	--	 DATEDIFF(DAY, @StartDate, @EndDate),
	--(((DATEDIFF(wk, @StartDate, @EndDate) * 2)
	--								  +(CASE WHEN DATENAME(dw, @StartDate) = 'Sunday' THEN 1 ELSE 0 END)
	--								  +(CASE WHEN DATENAME(dw, @EndDate) = 'Saturday' THEN 1 ELSE 0 END)))

	IF @Flag = 1 
		BEGIN
		--select @FDH , @LDH, ((DATEDIFF(DAY, @StartDate, @EndDate) - 
		--							  (((DATEDIFF(wk, @StartDate, @EndDate) * 2)
		--							  +(CASE WHEN DATENAME(dw, @StartDate) = 'Sunday' THEN 1 ELSE 0 END)
		--							  +(CASE WHEN DATENAME(dw, @EndDate) = 'Saturday' THEN 1 ELSE 0 END)))) ) , @Hr
			SET @RHrs =  @FDH + @LDH + 
									CASE WHEN ((DATEDIFF(DAY, @StartDate, @EndDate) -
									  (((DATEDIFF(wk, @StartDate, @EndDate) * 2)
									  +(CASE WHEN DATENAME(dw, @StartDate) = 'Sunday' THEN 1 ELSE 0 END)
									  +(CASE WHEN DATENAME(dw, @EndDate) = 'Saturday' THEN 1 ELSE 0 END)))) )  > 0 THEN 
									((DATEDIFF(DAY, @StartDate, @EndDate) -
									  (((DATEDIFF(wk, @StartDate, @EndDate) * 2)
									  +(CASE WHEN DATENAME(dw, @StartDate) = 'Sunday' THEN 1 ELSE 0 END)
									  +(CASE WHEN DATENAME(dw, @EndDate) = 'Saturday' THEN 1 ELSE 0 END)))) * @Hr) ELSE 0 END

		END
		ELSE
		BEGIN
			SET @RHrs =  DATEDIFF(HOUR, @StartDate, @EndDate) 
		END

		RETURN @RHrs;

END

GO

