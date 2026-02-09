CREATE PROCEDURE [Usp_Delete_EmploymentRate]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 13-01-2016
-- Description	: DELETE  EmploymentRate
-- Parameters	: Exec [Usp_Delete_EmploymentRate] 
						/*Parameters will pass soon*/
-- =============================================
 
-- Parameters for EmploymentRate Table
 @EmploymentOATXNID  INT =0
 ,@EmploymentRateID INT = 0
AS
BEGIN
	BEGIN TRY	
		DELETE FROM EmploymentRate Where EmploymentRateID = @EmploymentRateID
		exec Usp_GetAll_EmploymentRateByOATXN @EmploymentOATXNID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

