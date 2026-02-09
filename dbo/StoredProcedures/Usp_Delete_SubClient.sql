CREATE PROCEDURE [Usp_Delete_SubClient]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete SubClient for individual 
	--Parameters	: Exec [Usp_Delete_SubClient] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@SubClientIDs VARCHAR(1000)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1
			DELETE
				FROM SubClient
				WHERE SubClientID IN(SELECT ITEM FROM DelimitedSplit8K(@SubClientIDs,','))

			
		
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

