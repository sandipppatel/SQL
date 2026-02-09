

CREATE PROCEDURE [Beta_usp_Delete_HealthInsuranceCoverageType]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.HealthInsuranceCoverageType
	-- Parameters	: Exec [usp_Delete_HealthInsuranceCoverageType] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HealthInsuranceCoverageType Table 
	@CompanyID tinyint=1
	,@HealthInsuranceCoverageTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HealthInsuranceCoverageType WITH(NOLOCK)
				WHERE HealthInsuranceCoverageTypeID = @HealthInsuranceCoverageTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM HealthInsuranceCoverageType
			WHERE HealthInsuranceCoverageTypeID = @HealthInsuranceCoverageTypeID AND CompanyID=@CompanyID

			SET @ID = @HealthInsuranceCoverageTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

--=========

GO

