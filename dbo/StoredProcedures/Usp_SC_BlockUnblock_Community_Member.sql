
CREATE PROCEDURE [Usp_SC_BlockUnblock_Community_Member]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 12-01-2023
-- Description:	Block / Unblock Community Member
-- =============================================
@CommunityMemberBlockedMemberTxnID AS INT = 0,
@CommunityMemberID AS INT = 0,
@BlockCommunityMemberID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		IF (@CommunityMemberBlockedMemberTxnID = 0)
			BEGIN
				-- block member
				IF NOT EXISTS (SELECT TOP 1
							1
						FROM CommunityMemberBlockedMemberTxn WITH (NOLOCK)
						WHERE CommunityMemberID = @CommunityMemberID
						AND BlockCommunityMemberID = @BlockCommunityMemberID)
					BEGIN
						INSERT INTO [dbo].[CommunityMemberBlockedMemberTxn] ([CommunityMemberID]
						, [BlockCommunityMemberID]
						, [CreatedDate])
							VALUES (@CommunityMemberID, @BlockCommunityMemberID, GETDATE());

						SET @CommunityMemberBlockedMemberTxnID = IDENT_CURRENT('CommunityMemberBlockedMemberTxn');
					END
				ELSE 
					BEGIN
						SELECT TOP 1 @CommunityMemberBlockedMemberTxnID=CommunityMemberBlockedMemberTxnID
							FROM CommunityMemberBlockedMemberTxn WITH (NOLOCK)
							WHERE CommunityMemberID = @CommunityMemberID
							AND BlockCommunityMemberID = @BlockCommunityMemberID
					END
			END;
		ELSE
			BEGIN
				-- unblock member
				IF EXISTS (SELECT TOP 1
							1
						FROM CommunityMemberBlockedMemberTxn WITH (NOLOCK)
						WHERE CommunityMemberID = @CommunityMemberID
						AND BlockCommunityMemberID = @BlockCommunityMemberID)
				BEGIN
					DELETE FROM CommunityMemberBlockedMemberTxn
					WHERE CommunityMemberID = @CommunityMemberID
						AND BlockCommunityMemberID = @BlockCommunityMemberID;
				END;
			END;

		SELECT @CommunityMemberBlockedMemberTxnID;
	END TRY
	BEGIN CATCH		 
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

