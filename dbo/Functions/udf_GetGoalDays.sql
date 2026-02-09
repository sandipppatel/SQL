CREATE FUNCTION [dbo].[udf_GetGoalDays]
(
  @vl decimal(5,2),
  @GoalStartDate DATETIME,
  @StartDate	DATETIME,
  @EndDate 	 DATETIME
)
RETURNS int
AS
BEGIN
				Declare   @vll decimal(5,2) = 0.00
				Select @vll =   dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);

				IF @vll >= 21
					BEGIN
					

						--Select 'Month'
						DECLARE @SDT DATETIME = NULL,  @NumberOfDays INT= 0, @Dif int =1, @DifDay int =1	  
						IF @StartDate > @GoalStartDate 
							BEGIN
							 SET @SDT  = @StartDate
							END
						ELSE
							BEGIN
								SET @SDT  = @GoalStartDate
							END		 

						Select @Dif =  (datediff(month, @SDT, @EndDate)+1)
						Select @DifDay =  dbo.UDF_GetWorkDaysRemoveWeekend(@SDT, @EndDate); 
						
						SET	@NumberOfDays = 20  *  @Dif


						--SELECT 'adadadasdasdasdadad'  , @DifDay , @NumberOfDays , @Dif

						IF @DifDay < @NumberOfDays 
						BEGIN
							  IF  @DifDay > 20
							  BEGIN
											--Select '1'
									SET @NumberOfDays = ((@Dif-1) * 20 ) +  (@DifDay - ((@Dif-1) * 22))
							  END
							  
						END
						ELSE
						BEGIN
											--Select '2'
									IF @Dif = 12
									BEGIN
										SET @NumberOfDays = 12 * 20 
									END
									ELSE 
									BEGIN
										SET @NumberOfDays = ((@Dif-1) * 20 ) +  CASE WHEN (@DifDay - ((@Dif-1) * 22)) > 20 then 20 else (@DifDay - ((@Dif-1) * 22)) END
										IF @Dif * 20 <>  @NumberOfDays
										BEGIN
											SET @NumberOfDays = @Dif * 20 
										END
									END
						END
					END
					ELSE
					BEGIN
						 
						SET	@NumberOfDays =  (( @vll / 20.00) * 20.00)
						IF 	@NumberOfDays >= 21
						BEGIN
							SET @NumberOfDays = 20
						END
					END


  RETURN ISNULL(@NumberOfDays,1)
END

GO

