

CREATE PROCEDURE [Beta_usp_Get_ClientChecks]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 26-09-2017
	-- Description	: ClientChecks for individual ClientCheckID
	--Parameters	: Exec [Usp_Get_ClientChecks] @ClientCheckID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientCheckID INT = 0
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
		FROM ClientChecks CC WITH (NOLOCK) 
			LEFT OUTER JOIN TypesOfChecks toc WITH (NOLOCK) ON toc.ClientCheckID = CC.ClientCheckID
		WHERE CC.CompanyID=@CompanyID AND CC.ClientCheckID = @ClientCheckID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

