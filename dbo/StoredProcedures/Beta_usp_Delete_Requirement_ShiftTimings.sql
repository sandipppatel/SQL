
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 05/10/2018
	-- Description	: delete Requirement ShiftTimings 
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_Requirement_ShiftTimings]
@RequirementShiftTimingID INT=0		
AS
BEGIN
	BEGIN TRY
		DELETE [dbo].RequirementShiftTimings WHERE RequirementShiftTimingID=@RequirementShiftTimingID
		
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

