
CREATE PROCEDURE[Usp_SC_IU_CommunityChat]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 30-12-2022
-- Description:	Iu Community Chat for Talent Arbor
/*
Date		Name			Description
10-05-23	Suchit Khunt	ReplyChatID Added	
*/
-- =============================================
@CommunityChatID AS INT = 0,
@CommunityMemberIDTo AS INT = 0
, @CommunityMemberIDFrom AS INT = 0
, @ChatMessage AS VARCHAR(MAX) = NULL
, @ChatType AS INT = 0   -- 1- text, 2 - image, 3- audio, 4-video, 5-emojis, 6-doc
, @CommunityGroupID AS INT = NULL,
@ReplyChatID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY 

		IF (@CommunityChatID = 0 OR @CommunityChatID = NULL)
		BEGIN
		INSERT INTO [dbo].[CommunityChat] ([CommunityMemberIDTo],
			[CommunityMemberIDFrom],
			[ChatMessage],
			[TIMESTAMP],
			[Status],
			[ChatType],
			[CommunityGroupID],
			[ChatOriginMasterID],
			[ReplyChatID])
				VALUES (@CommunityMemberIDTo, @CommunityMemberIDFrom, @ChatMessage, GETDATE(), 0, @ChatType, @CommunityGroupID, 0, @ReplyChatID)
			 
			SET @CommunityChatID = IDENT_CURRENT('CommunityChat');			
		END;
		ELSE
		BEGIN
			UPDATE CommunityChat
			SET ChatMessage = @ChatMessage
			WHERE CommunityChatID = @CommunityChatID; 
		END;

		SELECT
			@CommunityChatID;
	END TRY
	BEGIN CATCH
	 
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

