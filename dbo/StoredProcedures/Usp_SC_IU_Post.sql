
CREATE PROCEDURE[Usp_SC_IU_Post]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-12-2022
-- Description:	IU Post
-- =============================================
@CommunityMemberID AS INT = 0,
@CommunityClientID AS INT = 0,
@PostType AS INT = 1,
@PostText AS VARCHAR(5000) = '',
@CommunityGroupID AS INT = NULL,
@ParticipantIDs AS VARCHAR(1024) = '',
@PostID AS INT = 0,
@IsActive AS BIT = 1
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		BEGIN TRANSACTION
		DECLARE @ID INT = @PostID;
		DECLARE @IsPublic BIT = 1;

		-- INSERT

		IF (@PostID = 0)
		BEGIN

			IF (@ParticipantIDs IS NULL
				OR @ParticipantIDs = '')
			BEGIN
				-- MARK POST AS PUBLIC POST AND SAVE THE POST TEXT
				INSERT INTO Post (PostType, PostedMemberID, CommunityClientID, text, IsPublic, CommunityGroupID)
					VALUES (@PostType, @CommunityMemberID, @CommunityClientID, @PostText, 1, @CommunityGroupID)

				SET @ID = IDENT_CURRENT('Post')
				SET @IsPublic = 1
			END
			ELSE
			BEGIN
				-- MARK POST AS PRIVATE POST AND SAVE THE POST TEXT
				INSERT INTO Post (PostType, PostedMemberID, CommunityClientID, text, IsPublic, CommunityGroupID)
					VALUES (@PostType, @CommunityMemberID, @CommunityClientID, @PostText, 0, @CommunityGroupID)

				SET @ID = IDENT_CURRENT('Post')
				SET @IsPublic = 0

				-- Need to save records into PostParticipant

				DECLARE @tblPostParticipant AS TABLE (
					ID INT IDENTITY (1, 1)
				   ,tempPostParticipant INT
				)

				INSERT INTO @tblPostParticipant (tempPostParticipant)
					SELECT
						[value]
					FROM STRING_SPLIT(@ParticipantIDs, ',')

				DECLARE @Min INT = 1
					   ,@Max INT = 0
				SELECT
					@Max = COUNT(1)
				FROM @tblPostParticipant

				WHILE @Min <= @Max
				BEGIN
				DECLARE @tempPostParticipant INT = 0
				SELECT
					@tempPostParticipant = tempPostParticipant
				FROM @tblPostParticipant
				WHERE ID = @Min

				INSERT INTO PostParticipant (PostID, CommunityMemberID)
					VALUES (@ID, @tempPostParticipant)

				SET @Min = @Min + 1
				END

			END

		END
		ELSE
		IF (@IsActive = 1)
		BEGIN
			-- UPDATE POST TEXT --

			IF (@ParticipantIDs IS NULL
				OR @ParticipantIDs = '')
			BEGIN
				-- MARK POST AS PUBLIC POST AND UPDATE THE POST TEXT
				UPDATE Post
				SET text = @PostText
				   ,IsPublic = 1
				   ,IsActive = 1
				   ,ModifiedDate = GETDATE()
				   ,CommunityGroupID = @CommunityGroupID
				WHERE PostID = @PostID

				-- SOFT DELETE PostParticipant IF ANY
				UPDATE PostParticipant
				SET IsActive = 0
				   ,ModifiedDate = GETDATE()
				WHERE PostID = @PostID

				SET @IsPublic = 1
			END
			ELSE
			BEGIN
				-- MARK POST AS PRIVATE POST AND UPDATE THE POST TEXT
				UPDATE Post
				SET text = @PostText
				   ,IsPublic = 0
				   ,IsActive = 1
				   ,ModifiedDate = GETDATE()
				   ,CommunityGroupID = @CommunityGroupID
				WHERE PostID = @PostID

				-- SOFT DELETE PostParticipant IF ANY
				UPDATE PostParticipant
				SET IsActive = 0
				   ,ModifiedDate = GETDATE()
				WHERE PostID = @PostID

				-- SAVE/UPDATE ALL NEW PARTICIPANT

				DECLARE @tblPostParticipant1 AS TABLE (
					ID INT IDENTITY (1, 1)
				   ,tempPostParticipant INT
				)

				INSERT INTO @tblPostParticipant1 (tempPostParticipant)
					SELECT
						[value]
					FROM STRING_SPLIT(@ParticipantIDs, ',')

				DECLARE @Min1 INT = 1
					   ,@Max1 INT = 0
				SELECT
					@Max1 = COUNT(1)
				FROM @tblPostParticipant1

				WHILE @Min1 <= @Max1
				BEGIN
				DECLARE @tempPostParticipant1 INT = 0
				SELECT
					@tempPostParticipant1 = tempPostParticipant
				FROM @tblPostParticipant1
				WHERE ID = @Min1

				IF NOT EXISTS (SELECT
							1
						FROM PostParticipant WITH (NOLOCK)
						WHERE PostID = @PostID
						AND CommunityMemberID = @tempPostParticipant1)
				BEGIN
					INSERT INTO PostParticipant (PostID, CommunityMemberID)
						VALUES (@PostID, @tempPostParticipant1)
				END
				ELSE
				BEGIN
					UPDATE PostParticipant
					SET IsActive = 1
					   ,ModifiedDate = GETDATE()
					WHERE PostID = @PostID
					AND CommunityMemberID = @tempPostParticipant1
				END

				SET @Min1 = @Min1 + 1
				END

				SET @IsPublic = 0
			END

		END
		ELSE
		BEGIN
			-- SOFT DELETE Post
			UPDATE Post
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID

			-- SOFT DELETE PostParticipant
			UPDATE PostParticipant
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID

			-- SOFT DELETE PostLikedBy
			UPDATE PostLikedBy
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID

			-- SOFT DELETE PostCommentBy
			UPDATE PostCommentBy
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID

			-- SOFT DELETE PostMedia
			UPDATE PostMedia
			SET IsActive = 0
			   ,ModifiedDate = GETDATE()
			WHERE PostID = @PostID
		END

		COMMIT TRANSACTION

	SELECT @ID;

		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		EXEC uspErrorHandling;
	END CATCH;

	SET NOCOUNT OFF;
END

GO

