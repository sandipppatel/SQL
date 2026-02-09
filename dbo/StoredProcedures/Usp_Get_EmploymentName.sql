

CREATE PROCEDURE [Usp_Get_EmploymentName]
-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 22-AUG-2019
	-- Description	: Get Hired Consultant Name
	--Parameters	: Exec [Usp_Get_EmploymentName] 
-- =============================================

@EmploymentOATXNID INT = 0
,@CompanyID INT = 0

AS
BEGIN
	BEGIN TRY
			SET NOCOUNT ON;

			SELECT NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') AS ConsultantName
				,CM.CompanyID
				,E.EmploymentOATXNID
			FROM Employment E WITH (NOLOCK)
				LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK) ON eoTXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID=eoTXN.OfferAcceptedTXNID
				LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID AND MS.ActionTaken=7
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			WHERE E.EmploymentOATXNID = @EmploymentOATXNID AND E.CompanyID = @CompanyID

			SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

