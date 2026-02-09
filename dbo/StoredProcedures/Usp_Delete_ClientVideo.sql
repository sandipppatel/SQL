
CREATE PROCEDURE [Usp_Delete_ClientVideo]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 26-Sept-17
	-- Description	: Delete ClientVideo for individual 
	--Parameters	: Exec [Usp_Delete_ClientVideo] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientVideoIDs VARCHAR(1000)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
				FROM ClientVideo
					WHERE ClientVideoID IN(SELECT item from DelimitedSplit8K(@ClientVideoIDs,','))

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

