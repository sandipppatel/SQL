
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description: Insert/update RequirementShiftTimings
-- Parameters	:	Exec [usp_IU_RequirementShiftTimings]  '09:00 AM','05:00 PM', 40, 28319
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementShiftTimings]
	-- Add the parameters for the stored procedure here		
		@RequirementShiftTimingFrom	varchar(8) = null ,
		@RequirementShiftTimingTo	varchar(8) = null ,
		@RequirementHoursPerWeek NUMERIC(8,2) = 0,
        @RequirementID int = 0 
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If (@RequirementShiftTimingFrom is not null or @RequirementShiftTimingFrom <> '') and (@RequirementShiftTimingTo is not null or @RequirementShiftTimingTo <> '')
	BEGIN
		IF @RequirementHoursPerWeek IS NULL
			BEGIN
				DECLARE @HoursDiff int=0
				set @HoursDiff=DATEDIFF(HOUR,  convert(datetime,@RequirementShiftTimingFrom),convert(datetime,@RequirementShiftTimingTo)) 
				set @RequirementHoursPerWeek=@HoursDiff * 5
			END
		if not Exists (select 1 from RequirementShiftTimings  with (nolock) where RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementShiftTimings 
				   (RequirementShiftTimingFrom, RequirementShiftTimingTo , RequirementHoursPerWeek
				   ,RequirementID,CompanyID )
				VALUES
				   (@RequirementShiftTimingFrom, @RequirementShiftTimingTo , @RequirementHoursPerWeek
				   ,@RequirementID,@CompanyID )
		END
		ELSE
		BEGIN
			Update RequirementShiftTimings  SET RequirementShiftTimingFrom = @RequirementShiftTimingFrom, 
					RequirementShiftTimingTo = @RequirementShiftTimingTo, RequirementHoursPerWeek = @RequirementHoursPerWeek
					,CompanyID=@CompanyID
				   Where RequirementID = @RequirementID  
		END
		END
	ELSE 
	BEGIN
		Delete From RequirementShiftTimings Where RequirementID = @RequirementID  
	END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

