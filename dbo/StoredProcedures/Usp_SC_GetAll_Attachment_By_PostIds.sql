
CREATE PROCEDURE [Usp_SC_GetAll_Attachment_By_PostIds] @Ids AS VARCHAR(MAX)
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-01-2023
-- Description:	Get all attachment by POST IDs
-- EXEC Usp_SC_GetAll_Attachment_By_PostIds '1236,1237'
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		SELECT
			PM.PostMediaID
		   ,PM.PostID
		   ,PM.MediaTypeID
		   ,PM.MediaContent
		   ,PM.MediaName
		   ,PM.MediaExtension
		   ,PM.MediaType
		FROM PostMedia PM WITH (NOLOCK)
		WHERE PM.PostID IN (SELECT
				value
			FROM dbo.STRING_SPLIT(@Ids, ','))
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

