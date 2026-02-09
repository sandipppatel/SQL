CREATE PROCEDURE [Beta_usp_Delete_Employment_Extension]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: April 20 2023
-- Description	: Delete Employee extension details
--Parameters	: Exec [Beta_usp_Delete_Employment_Extension] @EmployementExtensionID=1	
-- =============================================
 @EmployementExtensionID INT = 0,
 @CompanyID  TINYINT =0
AS
BEGIN
	BEGIN TRY
		---DELETING CHILD TABLE---
		IF EXISTS (SELECT 1 FROM EmploymentExtensionDetails where EmploymentExtensionID=@EmployementExtensionID AND CompanyID=@CompanyID)
			BEGIN
				DELETE FROM EmploymentExtensionDetails where EmploymentExtensionID=@EmployementExtensionID AND CompanyID=@CompanyID
				
			END

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

