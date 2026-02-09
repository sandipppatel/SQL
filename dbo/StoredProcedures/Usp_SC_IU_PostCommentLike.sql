
CREATE PROCEDURE[Usp_SC_IU_PostCommentLike]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 05-11-2022
-- Description:	IU Post Comment Like
-- =============================================
@CommunityMemberID INT = 0,
@PostCommentByID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT
					1
				FROM PostCommentLikedBy WITH (NOLOCK)
				WHERE PostCommentByID = @PostCommentByID
				AND CommunityMemberID = @CommunityMemberID)
		BEGIN
			BEGIN TRANSACTION;

			INSERT INTO PostCommentLikedBy (PostCommentByID, CommunityMemberID)
				VALUES (@PostCommentByID, @CommunityMemberID)

			COMMIT TRANSACTION
		END
		ELSE
		BEGIN
			BEGIN TRANSACTION;

			UPDATE PostCommentLikedBy
			SET IsActive = ~IsActive
			   ,ModifiedDate = GETDATE()
			WHERE PostCommentByID = @PostCommentByID
			AND CommunityMemberID = @CommunityMemberID

			COMMIT TRANSACTION
		END

		SELECT @PostCommentByID;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		EXEC dbo.Usperrorhandling;		 
	END CATCH;
END

GO

