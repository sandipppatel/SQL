
CREATE PROCEDURE[Usp_SC_IU_PostComment]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-12-2022
-- Description:	IU Post Comment
-- =============================================

@CommunityMemberID INT = 0,
@PostID INT = 0,
@Comment VARCHAR(2000) = NULL,
@CommentID INT = 0,
@IsActive INT = 1,
@ParentPostCommentByID INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY 

		DECLARE @ID INT = @CommentID;

		BEGIN TRANSACTION
		IF (@CommentID = 0) -- Insert New Record
		BEGIN
			INSERT INTO PostCommentBy (PostID, CommunityMemberID, Comment, ParentPostCommentByID)
				VALUES (@PostID, @CommunityMemberID, @Comment, @ParentPostCommentByID)
			SET @ID = IDENT_CURRENT('PostCommentBy')
		END
		ELSE
		IF (@IsActive = 1) -- Update record
		BEGIN
			UPDATE PostCommentBy
			SET Comment = @Comment
			   ,IsActive = 1
			   ,ModifiedDate = GETDATE()
			WHERE PostCommentByID = @CommentID
		END
		ELSE -- Soft delete record
		BEGIN
			UPDATE PostCommentBy
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostCommentByID = @CommentID
		END
		COMMIT TRANSACTION

		SELECT @ID;

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		EXEC dbo.Usperrorhandling;
		 
	END CATCH;
END

GO

