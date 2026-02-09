

CREATE PROCEDURE [Usp_Get_ClientChecks]
	-- =============================================
	-- Author		: Nehal T 
	-- Create date	: 25-Aug-16
	-- Description	: ClientChecks for individual ClientCheckID
	--Parameters	: Exec [Usp_Get_ClientChecks] @ClientCheckID=1
	-- =============================================
	@ClientCheckID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CC.ClientCheckID
			,CC.ClientID
			,CC.CheckID
			,CC.Summary
			,CC.BackgroundAgency
			,CC.IsESignAcceptable
			,CC.IMPComplianceNotes
			,CC.CreatedBy
			,CC.CreatedDate
			,CC.ModifiedBy
			,CC.ModifiedDate
			,toc.TypeOfCheckID
			,toc.TypeOfCheck
			,toc.TOCSummary
			,CC.ClientDivisionID
		FROM ClientChecks CC WITH (NOLOCK) 
			LEFT OUTER JOIN TypesOfChecks toc WITH (NOLOCK) ON toc.ClientCheckID = CC.ClientCheckID
		WHERE CC.ClientCheckID = @ClientCheckID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

