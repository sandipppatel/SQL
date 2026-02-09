

CREATE PROCEDURE [Beta_Usp_Get_ClientVideo]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 09-Oct-2018
	-- Description	: Client Video for individual ClientVideoID
	--Parameters	: Exec [Beta_Usp_Get_ClientVideo] @ClientVideoID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientVideoID INT = 0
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
		WHERE CompanyID=@CompanyID AND ClientVideoID = @ClientVideoID
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

