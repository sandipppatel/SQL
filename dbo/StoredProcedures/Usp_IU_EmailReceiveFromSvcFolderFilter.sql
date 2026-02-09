CREATE PROCEDURE [Usp_IU_EmailReceiveFromSvcFolderFilter]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update EmailReceiveFromSvcFolderFilter for individual 
/*
   Parameters	: Exec [Usp_IU_EmailReceiveFromSvcFolderFilter] 
					 @FolderFilterID = 1
					,@FolderFilterText = N'cyberThink.com'
					,@EmailFolderID  = 5
*/
-- =============================================
	@FolderFilterID INT = 0
	,@FolderFilterText VARCHAR(255) = NULL
	,@EmailFolderID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@FolderFilterText <> ''
				AND @FolderFilterText IS NOT NULL
				AND @EmailFolderID <> 0
				AND @EmailFolderID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM EmailFolderMaster WITH (NOLOCK)
						WHERE EmailFolderID = @EmailFolderID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM EmailReceiveFromSvcFolderFilter WITH (NOLOCK)
						WHERE FolderFilterID = @FolderFilterID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmailReceiveFromSvcFolderFilter (
					FolderFilterText
					,EmailFolderID
					)
				VALUES (
					RTRIM(LTRIM(@FolderFilterText))
					,@EmailFolderID
					)

				SET @ID = IDENT_CURRENT('EmailReceiveFromSvcFolderFilter')
			END
			ELSE
			BEGIN
				UPDATE [dbo].EmailReceiveFromSvcFolderFilter
				SET FolderFilterText = RTRIM(LTRIM(@FolderFilterText))
					,EmailFolderID = @EmailFolderID
				WHERE FolderFilterID = @FolderFilterID

				SET @ID = @FolderFilterID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

