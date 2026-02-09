CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetCaseName]   
-- ================================================================================================          
-- Author  : Hrishikesh Nangare          
-- Created on : 04/07/2025          
-- Description : Get Case Name          
-- Parameters : EXEC Usp_SC_CaseManagement_GetCaseName

-- ================================================================================================     
AS
BEGIN
	SET NOCOUNT ON; 		
	BEGIN TRY
		SELECT DISTINCT 
			CreatedByName AS value,
			CreatedByName AS text 
		FROM CaseManagementRequest R
		ORDER BY CreatedByName
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling   
	END CATCH
END

GO

