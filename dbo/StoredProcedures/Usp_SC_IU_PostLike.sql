
CREATE PROCEDURE[Usp_SC_IU_PostLike]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-12-2022
-- Description:	IU PostLike
-- =============================================
@CommunityMemberID INT = 0,
@PostID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT
					1
				FROM PostLikedBy WITH (NOLOCK)
				WHERE PostID = @PostID
				AND CommunityMemberID = @CommunityMemberID)
		BEGIN
			BEGIN TRANSACTION;

			INSERT INTO PostLikedBy (PostID, CommunityMemberID)
				VALUES (@PostID, @CommunityMemberID)

			COMMIT TRANSACTION
		END
		ELSE
		BEGIN
			BEGIN TRANSACTION;

			UPDATE PostLikedBy
			SET IsActive = ~IsActive
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID
			AND CommunityMemberID = @CommunityMemberID

			COMMIT TRANSACTION
		END

		SELECT @PostID;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		EXEC dbo.Usperrorhandling;		 
	END CATCH;
END

GO

