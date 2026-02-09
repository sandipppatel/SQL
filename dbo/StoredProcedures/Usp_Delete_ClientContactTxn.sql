
CREATE PROCEDURE [Usp_Delete_ClientContactTxn]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientContactTxn for individual 
	--Parameters	: Exec [Usp_Delete_ClientContactTxn] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientContactTxnIDs VARCHAR(1000)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
				FROM ClientContactTxn
					WHERE ClientContactTxnID IN(SELECT item from DelimitedSplit8K(@ClientContactTxnIDs,','))

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

