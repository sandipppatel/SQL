
CREATE PROCEDURE[Usp_SC_IU_CommunityChat_Attachment]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 30-12-2022
-- Description:	Iu Community Chat attachment for Talent Arbor
-- =============================================
@CommunityChatAttachmentID AS INT = 0,
@CommunityChatID AS INT = 0,
@FileName AS VARCHAR(300) = NULL,
@FileExtension AS VARCHAR(10) = NULL,
@FileType AS VARCHAR(255) = NULL,
@FileContent AS VARBINARY(MAX) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[CommunityChatAttachment] ([CommunityChatID]
		, [FileName]
		, [FileExtension]
		, [FileType]
		, [FileContent]
		, [CreatedDate])
			VALUES (@CommunityChatID, @FileName, @FileExtension, @FileType, @FileContent, GETDATE())
		COMMIT TRANSACTION;

		SET @CommunityChatAttachmentID = IDENT_CURRENT('CommunityChatAttachment');
		
		SELECT
			@CommunityChatID;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

