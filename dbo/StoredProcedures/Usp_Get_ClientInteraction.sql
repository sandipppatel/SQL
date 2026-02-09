

CREATE PROCEDURE [Usp_Get_ClientInteraction]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 31-Aug-2017
	-- Description	: Client Interaction for individual ClientInteractionID
	--Parameters	: Exec [Usp_Get_ClientInteraction] @ClientInteractionID=1
	-- =============================================
	@ClientInteractionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientInteractionID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID					
		FROM ClientInteraction WITH (NOLOCK)
		WHERE ClientInteractionID = @ClientInteractionID
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

