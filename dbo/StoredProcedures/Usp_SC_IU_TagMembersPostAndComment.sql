
CREATE PROCEDURE[Usp_SC_IU_TagMembersPostAndComment]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-01-2023
-- Description:	Insert all tag members
-- =============================================
@TagMembers TT_SC_TagMember READONLY,
@PostID AS INT = NULL,
@PostCommentByID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DELETE FROM TagMemberInPostOrCommentTxn
		WHERE PostID = @PostID
			AND PostCommentByID = @PostCommentByID;

		INSERT INTO [dbo].[TagMemberInPostOrCommentTxn] ([CommunityMemberID]
		, [PostID]
		, [PostCommentByID])

			SELECT
				CommunityMemberID
			   ,PostID
			   ,PostCommentByID
			FROM @TagMembers;

		SELECT
			1;
	END TRY
	BEGIN CATCH

		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

