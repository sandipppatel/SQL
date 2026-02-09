
CREATE PROCEDURE [Usp_Delete_ClientDiscount]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Delete ClientDiscount for individual 
	--Parameters	: Exec [Usp_Delete_ClientDiscount] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientDiscountIDs VARCHAR(100)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1

			DELETE
			FROM ClientDiscount
			WHERE ClientDiscountID IN (SELECT ITEM FROM DelimitedSplit8K(@ClientDiscountIDs,','))
		

		select @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

