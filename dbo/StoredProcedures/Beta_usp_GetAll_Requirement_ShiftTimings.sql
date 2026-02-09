-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 05/10/2018
	-- Description	: GetALL Requirement ShiftTimings By reqID
-- =============================================
CREATE PROCEDURE [Beta_usp_GetAll_Requirement_ShiftTimings]
@CompanyID TINYINT=0
,@RequirementID INT = NULL
AS
BEGIN
	BEGIN TRY
		SELECT  RequirementShiftTimingID
			,RequirementShiftTimingFrom
			,RequirementShiftTimingTo
			,RequirementHoursPerWeek
			,RequirementID
			,FirstTimeZoneId as TimeZoneCode
		FROM [dbo].RequirementShiftTimings 
			WHERE CompanyID=@CompanyID
			AND RequirementID=@RequirementID
		
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

