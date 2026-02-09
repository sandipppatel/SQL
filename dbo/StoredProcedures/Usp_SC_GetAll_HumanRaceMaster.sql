
CREATE PROCEDURE [Usp_SC_GetAll_HumanRaceMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 10-Nov-2022
-- Description: Get all Human Race
-- EXEC Usp_SC_GetAll_HumanRaceMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			HumanRaceID
			,HumanRaceText
	  FROM HumanRaceMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

