
CREATE PROCEDURE[Usp_SC_IU_PostMediaAttachment] @PostMediaID INT = 0,
@PostID INT = 0,
@MediaTypeID INT = 0,
@MediaName VARCHAR(300) = NULL,
@FileExtension VARCHAR(10) = NULL,
@MediaType VARCHAR(255) = NULL,
@MediaContent VARBINARY(MAX) = NULL,
@PostText AS VARCHAR(1024) = '',
@PostType AS INT = 1,
@CommunityMemberID AS INT = 0,
@CommunityClientID AS INT = 0,
@CommunityGroupID AS INT = NULL
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-12-2022
-- Description:	IU Media for the POST
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY

		IF (@PostID = 0)
		BEGIN
			INSERT INTO Post (PostType, PostedMemberID, CommunityClientID, text, IsPublic, CommunityGroupID)
				VALUES (@PostType, @CommunityMemberID, @CommunityClientID, @PostText, 1, @CommunityGroupID)

			SET @PostID = IDENT_CURRENT('Post');
		END;
		ELSE
		BEGIN
			UPDATE Post
			SET text = @PostText
			   ,IsPublic = 1
			   ,IsActive = 1
			   ,ModifiedDate = GETDATE()
			   ,CommunityGroupID = @CommunityGroupID
			WHERE PostID = @PostID;
		END;


		-- Soft Delete all other attachments
		UPDATE [dbo].PostMedia
		SET IsActive = 0
		   ,ModifiedDate = GETDATE()
		WHERE PostID = @PostID;


		INSERT INTO [dbo].PostMedia (PostID,
		MediaTypeID,
		MediaContent,
		MediaName,
		MediaExtension,
		MediaType,
		IsActive,
		CreatedDate)
			VALUES (@PostID, @MediaTypeID, @MediaContent, REPLACE(@MediaName, ',', ''), @FileExtension, @MediaType, 1, GETDATE());


		SET @PostMediaID = IDENT_CURRENT('PostMedia');

		SELECT
			@PostMediaID;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH

		EXEC uspErrorHandling;

	END CATCH;
END;

GO

