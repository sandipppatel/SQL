

CREATE PROCEDURE [Usp_Get_ClientVideo]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 26-Sept-2017
	-- Description	: Client Video for individual ClientVideoID
	--Parameters	: Exec [Usp_Get_ClientVideo] @ClientVideoID=1
	-- =============================================
	@ClientVideoID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientVideoID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID					
		FROM ClientVideo WITH (NOLOCK)
		WHERE ClientVideoID = @ClientVideoID
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

