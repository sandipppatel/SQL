

CREATE PROCEDURE [Usp_Delete_ClientChecks]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 25-Aug-17
	-- Description	: Delete ClientChecks for individual 
	--Parameters	: Exec [Usp_Delete_ClientChecks] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientCheckIDs VARCHAR(100)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
			FROM ClientChecks
			WHERE ClientCheckID IN (SELECT ITEM FROM DelimitedSplit8K(@ClientCheckIDs,','))		

		select @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

