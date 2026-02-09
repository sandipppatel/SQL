
CREATE PROCEDURE [Usp_Delete_ClientInteraction]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 04-Sept-17
	-- Description	: Delete ClientInteraction for individual 
	--Parameters	: Exec [Usp_Delete_ClientInteraction] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientInteractionIDs VARCHAR(1000)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
				FROM ClientInteraction
					WHERE ClientInteractionID IN(SELECT item from DelimitedSplit8K(@ClientInteractionIDs,','))

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

