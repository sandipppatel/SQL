

CREATE PROCEDURE [Beta_Usp_Get_ClientInteraction]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 08-Oct-2018
	-- Description	: Client Interaction for individual ClientInteractionID
	--Parameters	: Exec [Beta_Usp_Get_ClientInteraction] @ClientInteractionID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientInteractionID INT = 0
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
		WHERE CompanyID=@CompanyID AND ClientInteractionID = @ClientInteractionID
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

