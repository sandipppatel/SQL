CREATE PROCEDURE [Beta_usp_Career_Is_ScreeningTestActive]
-- =============================================
--	Author : Haresh Kyada
-- Create date : 21-11-2019
-- Description : Insert/update assessment question Answer on requirement level by candidate attemp screening test
-- =============================================	
@RequirementID INT=NULL	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		IF @RequirementID>0
			BEGIN
				IF EXISTS(SELECT 1 FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID=@RequirementID AND IsActive=1)
					BEGIN
						SELECT 1
					END
				ELSE
					BEGIN
						SELECT 0
					END
			END
		ELSE
			BEGIN
				SELECT 0
			END
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

