
CREATE PROCEDURE [usp_Get_CustomerComplainStatusMaster]
	-- =============================================
	-- Author: Nehal Thakkar
	-- Create date	: 08/09/2017
	-- Description	: CustomerComplainStatusMaster for individual CustomerComplainStatusID
	--Parameters	: Exec [Usp_Get_CustomerComplainStatusMaster] @CustomerComplainStatusID=1
	-- =============================================
	@CustomerComplainStatusID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CustomerComplainStatusID
			,CustomerComplainStatusText
		FROM CustomerComplainStatusMaster WITH (NOLOCK)
		WHERE CustomerComplainStatusID = @CustomerComplainStatusID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

