


CREATE PROCEDURE [Beta_usp_Delete_PayRateTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.PayRateTypeMaster
	-- Parameters	: Exec [usp_Delete_PayRateTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for PayRateTypeMaster table
	@CompanyID tinyint=1
	,@PayRateTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PayRateTypeMaster WITH(NOLOCK)
				WHERE PayRateTypeID = @PayRateTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM PayRateTypeMaster
			WHERE PayRateTypeID = @PayRateTypeID AND CompanyID=@CompanyID

			SET @ID = @PayRateTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

