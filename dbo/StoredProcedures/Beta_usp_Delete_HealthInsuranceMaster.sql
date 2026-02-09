


CREATE PROCEDURE [Beta_usp_Delete_HealthInsuranceMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.HealthInsuranceMaster
	-- Parameters	: Exec [usp_Delete_HealthInsuranceMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HealthInsuranceMaster Table 
	@CompanyID tinyint=1
	,@HealthInsuranceID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HealthInsuranceMaster WITH(NOLOCK)
				WHERE HealthInsuranceID = @HealthInsuranceID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM HealthInsuranceMaster
			WHERE HealthInsuranceID = @HealthInsuranceID AND CompanyID=@CompanyID

			SET @ID = @HealthInsuranceID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

