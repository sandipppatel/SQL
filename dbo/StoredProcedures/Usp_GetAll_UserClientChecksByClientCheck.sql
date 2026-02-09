
CREATE PROCEDURE [Usp_GetAll_UserClientChecksByClientCheck]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 09-Sep-17
	-- Description	: Get All Record of dbo.ClientChecks
	--Parameters	: Exec [Usp_GetAll_UserClientChecksByClientCheck] 2
	-- =============================================
	@ClientCheckID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT UCCs.UserClientCheckID			
			,UCCs.ClientCheckID
			,UCCs.OfferAcceptedID
			,IsChecked
			,UserComment
			,UCCs.CreatedBy
			,UCCs.CreatedDate
			,UCCs.ModifiedBy
			,UCCs.ModifiedDate			
		FROM UserClientChecks UCCs WITH (NOLOCK)
			--INNER JOIN ClientChecks CCs WITH (NOLOCK)
				--ON UCCs.ClientCheckID=CCs.ClientCheckID			
		WHERE UCCs.ClientCheckID=@ClientCheckID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

