
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 12-05-2023
-- Description:	Save Chat Message
-- =============================================
CREATE PROCEDURE [Usp_SC_FlagSave_CommunityChat]
@CommunityMemberID AS INT = 0,
@CommunityChatID AS INT = 0,
@ChatFlagType AS INT
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1 * FROM CommunityChatFlagTxn WITH(NOLOCK) WHERE CommunityChatID  = @CommunityChatID AND ChatFlagType = @ChatFlagType AND CommunityMemberID = @CommunityMemberID)
		BEGIN
		INSERT INTO [dbo].[CommunityChatFlagTxn]
           ([CommunityChatID]
           ,[CommunityMemberID]
           ,[ChatFlagType])
		VALUES
           (@CommunityChatID
           ,@CommunityMemberID
           ,@ChatFlagType)
		END;
		ELSE
		BEGIN
			DELETE FROM CommunityChatFlagTxn WHERE CommunityChatID  = @CommunityChatID AND ChatFlagType = @ChatFlagType AND CommunityMemberID = @CommunityMemberID;
		END;
				 
		SELECT @CommunityChatID;
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

