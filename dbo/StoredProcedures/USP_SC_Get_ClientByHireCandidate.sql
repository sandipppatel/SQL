

CREATE PROCEDURE [USP_SC_Get_ClientByHireCandidate]
	-- =============================================
	-- Author		: SUNIL PATEL
	-- Create date	: 28th Nov 2022
	-- Description	: Get the Client By Hire Canndidate 
	--Parameters	: Exec [USP_SC_Get_ClientByHireCandidate] 5166	
	-- =============================================
	@CandidateID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SELECT DISTINCT EOAT.EmploymentMasterID,CM.ClientName,FCM.FinanceClientID AS ClientID,CONCAT(CDM.FirstName,' ', CDM.LastName) AS EmployeeName,RM.RequirementID
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
			INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
			Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.ClientID = CM.ClientID
			Inner Join FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			LEFT JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = EOAT.EmploymentMasterID
			LEFT JOIN CandidateMaster CDM WITH(NOLOCK) ON EM.CandidateID = CDM.CandidateID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 	
					) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID	AND destrank=1		
			WHERE EPS.EmploymentProjectStatusMasterID = 1
			AND HSM.HiringStatusID = 2 
			AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null)
			AND EM.CandidateID = @CandidateID
				
			--WHERE ((EPS.EmploymentProjectStatusMasterID IN (1,12)
			--AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null))
			--OR (EPS.EmploymentProjectStatusMasterID NOT IN (1,11,12,13) AND (CAST(a.EmploymentExpectedEndDate as DateTime) + 10) > GETDATE()))
			--AND HSM.HiringStatusID = 2 
			--AND EM.CandidateID = @CandidateID
			

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

