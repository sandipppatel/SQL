
CREATE PROCEDURE[Usp_SC_Remove_PostComment]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-01-2023
-- Description:	Remove Post Comment
-- =============================================
@PostCommentByID AS INT = 0,
@CommunityMemberID AS INT = 0,
@PostID AS INT = 0,
@IsAdmin AS BIT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		Update PostCommentBy SET IsActive = 0
		WHERE PostCommentByID = @PostCommentByID
			AND ((CommunityMemberID = @CommunityMemberID) OR (@IsAdmin = 1 AND 1=1)) 
			AND PostID = @PostID;

		SELECT
			@PostCommentByID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

