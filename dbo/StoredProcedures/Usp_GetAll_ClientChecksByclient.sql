

CREATE PROCEDURE [Usp_GetAll_ClientChecksByclient]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 25-Aug-17
	-- Description	: Get All Record of dbo.ClientChecks
	--Parameters	: Exec [Usp_GetAll_ClientChecksByclient] 87
	-- =============================================
	@ClientID INT = 0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CCs.ClientCheckID
			,CM.CheckID
			,CCs.ClientID
			,CM.Checks
			,Summary
			,BackgroundAgency
			,IsESignAcceptable
			,IMPComplianceNotes
			,CCs.CreatedBy
			,CCs.CreatedDate
			,CCs.ModifiedBy
			,CCs.ModifiedDate
			,toc.TypeOfCheckID
			,toc.TypeOfCheck
			,toc.TOCSummary
			,CLM.ClientName
			,CCs.ClientDivisionID
			,CD.DivisionTypeText	
			--,UCCs.UserClientCheckID
			--,UCCs.UserComment AS UserClientChecksComment
			--,UCCs.OfferAcceptedID
		FROM ClientChecks CCs WITH (NOLOCK)
			INNER JOIN CheckMaster CM WITH (NOLOCK)
				ON CM.CheckID=CCs.CheckID
			INNER JOIN ClientMaster CLM WITH (NOLOCK)
				ON CLM.ClientID = CCs.ClientID
			LEFT OUTER JOIN TypesOfChecks toc WITH (NOLOCK) ON toc.ClientCheckID = CCs.ClientCheckID
			Left Join ClientDivision CD WITH (NOLOCK) ON CD.ClientDivisionID = CCs.ClientDivisionID
			--LEFT OUTER JOIN UserClientChecks UCCs WITH (NOLOCK) ON UCCs.ClientCheckID=CCs.ClientCheckID			
		WHERE CCs.ClientID = @ClientID 
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

