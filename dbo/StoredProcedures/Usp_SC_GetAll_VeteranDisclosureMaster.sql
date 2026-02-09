
CREATE PROCEDURE [Usp_SC_GetAll_VeteranDisclosureMaster]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 30 AUG 2020
-- Description: Get all Veteran Disclosure Master
-- EXEC Usp_SC_GetAll_VeteranDisclosureMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			VeteranDisclosureID
			,VeteranDisclosureText
	  FROM VeteranDisclosureMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

