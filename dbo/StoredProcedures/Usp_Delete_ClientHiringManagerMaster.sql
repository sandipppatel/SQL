CREATE PROCEDURE [Usp_Delete_ClientHiringManagerMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientHiringManagerMaster for individual 
	--Parameters	: Exec [Usp_Delete_ClientHiringManagerMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientHiringManagerIDs VARCHAR(1000) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

		IF @ClientHiringManagerIDs IS NOT NULL AND @ClientHiringManagerIDs<>''
		BEGIN
			IF OBJECT_ID('tempdb..#TempAddressID') IS NOT NULL
			BEGIN
				DROP TABLE #TempAddressID 
			END

			Create TABLE #TempAddressID (AddressID int )

			INSERT INTO #TempAddressID(AddressID)
			SELECT AddressID FROM ClientHiringManagerContactTxn 
				WHERE ClientHiringManagerID  IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))

			DELETE FROM ClientHiringManagerContactTxn 
				WHERE ClientHiringManagerID  IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))

			
			DELETE FROM ClientHiringManagerMaster
				WHERE ClientHiringManagerID IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))

			DELETE FROM AddressMaster WHERE AddressID IN(SELECT AddressID FROM #TempAddressID)

			DROP TABLE #TempAddressID 
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

