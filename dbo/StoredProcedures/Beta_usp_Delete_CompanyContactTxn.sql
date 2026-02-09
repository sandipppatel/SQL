

CREATE PROCEDURE [Beta_usp_Delete_CompanyContactTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: Delete CompanyContactTxn for individual 
	--Parameters	: Exec [Usp_Delete_CompanyContactTxn] @CompanyContactTxnID=2
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyContactTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			,	@AddressID INT

		 SELECT @AddressID=AddressID,@CompanyContactTxnID=CompanyContactTxnID
				FROM CompanyContactTxn WITH (NOLOCK)
				WHERE CompanyContactTxnID = @CompanyContactTxnID
		IF (@AddressID <> 0
				AND @AddressID IS NOT NULL
				AND @CompanyContactTxnID <> 0
				AND @CompanyContactTxnID IS NOT NULL
				)
		BEGIN
			DELETE
			FROM CompanyContactTxn
			WHERE CompanyContactTxnID = @CompanyContactTxnID

			DELETE
			FROM AddressMaster
			WHERE AddressID = @AddressID
			
			

			SET @ID = @CompanyContactTxnID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

