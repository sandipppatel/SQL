
CREATE PROCEDURE [Beta_usp_Get_CustomerComplainStatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: CustomerComplainStatusMaster for individual CustomerComplainStatusID
	--Parameters	: Exec [Usp_Get_CustomerComplainStatusMaster] @CustomerComplainStatusID=1
	-- =============================================
	@CompanyID tinyint=1
	,@CustomerComplainStatusID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CustomerComplainStatusID
			,CustomerComplainStatusText
		FROM CustomerComplainStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 CustomerComplainStatusID = @CustomerComplainStatusID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

