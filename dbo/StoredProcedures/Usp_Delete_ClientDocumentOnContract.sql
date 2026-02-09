
CREATE PROCEDURE [Usp_Delete_ClientDocumentOnContract]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientDocumentOnContract for individual 
	--Parameters	: Exec [Usp_Delete_ClientDocumentOnContract] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientDocumentOnContractIDs VARCHAR(MAX)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

			--DELETE
			--FROM ClientDocumentOnContract
			--WHERE ClientDocumentOnContractID IN(SELECT ITEM FROM DelimitedSplit8K(@ClientDocumentOnContractIDs,','))

			SET @ID = 1
		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

