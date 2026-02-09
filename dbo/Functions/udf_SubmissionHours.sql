
CREATE FUNCTION [dbo].[udf_SubmissionHours]
-- =============================================
-- Author:		sandip patel
-- Create date: 
-- Description:	Fetch the Day or Hour Value based on passing para date range.
-- =============================================
(
	-- Add the parameters for the function here
	@ReOpenDate datetime,
	@SubmissionDate Datetime,
	@CreatedDate DateTime,
	@Type Char
)
RETURNS INT
AS
BEGIN
	-- Declare the return variable here
	DECLARE @ResultVar INT, @theMinutes INT =0

	 SET @theMinutes =  CASE WHEN DATEDIFF(DAY,ISNULL(@ReOpenDate, @CreatedDate),@SubmissionDate)< 0 OR @ReOpenDate > @SubmissionDate THEN
							 DATEDIFF(MI, @CreatedDate, @SubmissionDate) - 
									  (((DATEDIFF(wk, @CreatedDate, @SubmissionDate) * 2)
									  +(CASE WHEN DATENAME(dw, @CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)
									  +(CASE WHEN DATENAME(dw, @SubmissionDate) = 'Saturday' THEN 1 ELSE 0 END)) * 1440)
					ELSE
						  DATEDIFF(MI, @ReOpenDate, @SubmissionDate) - 
									(((DATEDIFF(wk, @ReOpenDate, @SubmissionDate) * 2)
									+(CASE WHEN DATENAME(dw, @ReOpenDate) = 'Sunday' THEN 1 ELSE 0 END)
									+(CASE WHEN DATENAME(dw, @SubmissionDate) = 'Saturday' THEN 1 ELSE 0 END)) * 1440)
					END
				
			IF @Type = 'D'	 
				BEGIN 
					SET @ResultVar =  @theMinutes / 1440  
				END 
			ELSE IF @Type = 'H'	 
				BEGIN
					SET @ResultVar =   (@theMinutes % 1440) / 60   
				END
			ELSE IF @Type = 'M'	 
				BEGIN 
					 SET @ResultVar =    (@theMinutes % 60)   
				END
							
	-- Return the result of the function
	RETURN @ResultVar

END

GO

