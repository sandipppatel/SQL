

CREATE PROCEDURE [USP_SC_GetAll_AdditionalCompensationMaster]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 28 JUL 2022
-- Description	: Get all additional Payrate 
-- EXEC USP_SC_GetAll_AdditionalCompensationMaster
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT AdditionalCompensationID
			,AdditionalCompensationText	
		FROM AdditionalCompensationMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

