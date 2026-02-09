


CREATE PROCEDURE [Beta_usp_Delete_IncentiveMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.IncentiveMaster
	-- Parameters	: Exec [usp_Delete_IncentiveMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for IncentiveMaster Table 
	@CompanyID tinyint=1
	,@IncentiveID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveMaster WITH(NOLOCK)
				WHERE IncentiveID = @IncentiveID  AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IncentiveMaster
			WHERE IncentiveID = @IncentiveID AND CompanyID=@CompanyID

			SET @ID = @IncentiveID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

