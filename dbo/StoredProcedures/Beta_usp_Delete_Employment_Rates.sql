CREATE PROCEDURE [Beta_usp_Delete_Employment_Rates]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 02/24/2019
-- Description	: DELETE  EmploymentRate
-- Parameters	: Exec [Beta_usp_Delete_Employment_Rates] 						
-- =============================================
 
-- Parameters for EmploymentRate Table
 @EmploymentRateID INT = 0
 ,@CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY	
		DELETE FROM EmploymentRate Where EmploymentRateID = @EmploymentRateID AND CompanyID=@CompanyID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

