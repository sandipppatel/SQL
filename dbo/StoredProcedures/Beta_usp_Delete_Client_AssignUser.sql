CREATE PROCEDURE [Beta_usp_Delete_Client_AssignUser]
-- =============================================
	-- Author :Shailesh Desai
	-- Create date	: 11/SEPT/2019
	-- Description	: delete Multiple AM 
-- =============================================
@CHTID INT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=NULL
	
AS
BEGIN
	BEGIN TRY

		DECLARE @IsExist INT = 0,@UserID INT = 0,@RoleID INT = 0

		SELECT @UserID = UserID,@RoleID = RoleID FROM ClientHoldingTxn WITH(NOLOCK) WHERE ClientHoldingTxnID = @CHTID
		IF(@RoleID = 11)
			BEGIN
				SELECT top 1 @IsExist = 1 FROM RequirementUserTxn WITH(NOLOCK) WHERE SDMID = @UserID
			END
		IF(@IsExist > 0)
			BEGIN
				SELECT 1
			END
		ELSE
			BEGIN
				UPDATE ClientHoldingTxn 
				SET IsActive = 0,
					ModifiedBy = @CreatedOrModifiedBy,
					ModifiedDate = GETDATE()
				WHERE ClientHoldingTxnID = @CHTID	
					AND CompanyID = @CompanyID	

				SELECT 0
			END
		
		
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

