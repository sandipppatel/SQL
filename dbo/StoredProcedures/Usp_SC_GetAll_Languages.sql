


CREATE PROCEDURE [Usp_SC_GetAll_Languages]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 18 NOV 2022
-- Description: Get all Language master list
-- =============================================

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
      [LanguageID],
	  [Language]      
  FROM LanguageMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

