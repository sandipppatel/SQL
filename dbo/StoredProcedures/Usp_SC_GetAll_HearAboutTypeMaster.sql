
CREATE PROCEDURE [Usp_SC_GetAll_HearAboutTypeMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 10-Nov-2022
-- Description: Get all Veteran Disclosure Master
-- EXEC Usp_SC_GetAll_HearAboutTypeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			HearAboutID
			,HearAboutText
	  FROM HearAboutMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

