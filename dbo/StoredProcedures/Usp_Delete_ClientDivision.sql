

CREATE PROCEDURE [Usp_Delete_ClientDivision]
	-- =============================================
	-- Author: SANDIP PATEL
	-- Create date	: 03-OCT-17
	-- Description	: Delete ClientDivision for individual 
	--Parameters	: Exec [Usp_Delete_ClientDivision] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientDivisionIDs VARCHAR(100)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
			FROM ClientDivision
			WHERE ClientDivisionID IN (SELECT ITEM FROM DelimitedSplit8K(@ClientDivisionIDs,','))
		

		select @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

