CREATE PROCEDURE [Beta_usp_GetAll_HiresConsultants]
--=================================================================
--	Author		:	Shailesh Desai
--	Created date:	22-Aug-2018
--	Description :	Get Hired Candidate
--	Parameters	:	Exec [Beta_usp_GetAll_HiresConsultants] 'donna',1,0
--=================================================================
@CompanyID INT=0	 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CM.CandidateID
			,EOTxn.EmploymentOATXNID
			,isnull(CM.FirstName,'') +' '+ isnull(CM.LastName,'') as CandidateName 
		FROM Selection S WITH (NOLOCK)
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
		INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
		INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
		LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
		INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
		INNER JOIN ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID
		WHERE SS.ActionID = 7
			AND clm.ClientID <> 110
			AND MS.ActionTaken = 7 AND OAM.HiringStatusID=2
			AND EOTxn.EmploymentOATXNID IS NOT NULL
			AND SS.CompanyID=@CompanyID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

