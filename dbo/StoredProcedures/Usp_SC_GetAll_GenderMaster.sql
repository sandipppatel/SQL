

CREATE PROCEDURE [Usp_SC_GetAll_GenderMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 10-Nov-2022
-- Description: Get all Gender
-- EXEC Usp_SC_GetAll_GenderMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			GenderID
			,GenderText
	  FROM GenderMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

