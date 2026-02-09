



CREATE PROCEDURE [Usp_SC_I_RequirementProcessTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 27-04-2022
-- Description:	Add records in RequirementProcessTxn
-- =============================================
@RequirementID AS INT = 0,
@JobCollectionID AS INT = 0,
@IsProcess AS BIT = 0,
@UserEmail AS NVARCHAR(255) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	DECLARE @ID AS INT = 0;
	IF NOT EXISTS (SELECT TOP 1 * FROM RequirementProcessTxn RPT WITH(NOLOCK) WHERE RPT.RequirementID = @RequirementID)
		BEGIN
		BEGIN TRANSACTION;
			DECLARE @UserID INT = 0;
			SET @UserID = (SELECT TOP 1 UserID FROM UserMaster WHERE UserEmail = @UserEmail);

			INSERT INTO [dbo].[RequirementProcessTxn]
			       ([RequirementID]
			       ,[JobCollectionID]
			       ,[IsProcess]
			       ,[CreatedBy]
			       ,[CreatedDate])
			 VALUES
			       (@RequirementID
			       ,@JobCollectionID
			       ,@IsProcess
			       ,@UserID
			       ,GETUTCDATE())
			SET @ID = IDENT_CURRENT('RequirementProcessTxn');
		COMMIT TRANSACTION;
	END;
	ELSE
	BEGIN
		IF(@JobCollectionID > 0)
		BEGIN
			UPDATE RequirementProcessTxn SET JobCollectionID = @JobCollectionID WHERE RequirementID = @RequirementID;
		END;	
	END;		
	SELECT @ID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

