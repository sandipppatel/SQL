CREATE PROCEDURE [Usp_Service_VisaExpiryNotification]
/*
Author		: Sandip Patel
Updated On	: 19/08/2015
Description	: check all current visa expiry if visa is expired or expiry date is comming soon after one month the send notification to HR.
Parameters	: Exec [Usp_Service_VisaExpiryNotification]
*/
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		SELECT	
			ROW_NUMBER() OVER (
				ORDER BY Ss.SelectionID ASC
			) AS 'Rownum'
			,CM.ClientName
			,RM.RequirementCode
			,JTM.JobTitleText		
			,ISNULL(nullif(CONCAT(Cand.FirstName,' ',NULLIF(CONCAT(Cand.LastName,' '),' ')),''),Cand.Email)AS CandidateName
			,EPSM.EmploymentProjectStatusText		
			,Cand.CandidateID
			,RM.RequirementID
			,e.EmploymentStartDate
			,enddate.EmploymentEndDate
			,vm.VisaName
			,CVisa.VisaExpiryDate				
		FROM  OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN	OfferAcceptedTXN OAT WITH(NOLOCK)		ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN	MultipleSelection MS WITH(NOLOCK)		ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN	Selection S WITH(NOLOCK)				ON S.SelectionID=MS.SelectionID
			INNER JOIN	RequirementMaster RM WITH(NOLOCK)		ON RM.RequirementID=S.RequirementID
			INNER JOIN	JobTitleMaster JTM WITH(NOLOCK)			ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN	ClientMaster CM WITH(NOLOCK)			ON CM.ClientID=RM.ClientID
			INNER JOIN	CandidateMaster Cand WITH(NOLOCK)		ON Cand.CandidateID=S.CandidateID
			INNER JOIN	CandidateVisa CVisa WITH(NOLOCK)		ON CVisa.CandidateID=Cand.CandidateID
			LEFT JOIN VisaMaster VM WITH(NOLOCK)				ON vm.VisaID=CVisa.VisaID
			LEFT JOIN	SingleSelection SS WITH(NOLOCK)			ON SS.SelectionID=S.SelectionID
			INNER JOIN	HiringStatusMaster HSM WITH(NOLOCK)		ON HSM.HiringStatusID=OAM.HiringStatusID
			INNER JOIN	EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT JOIN	Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
			LEFT OUTER JOIN	EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN	EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID								
			LEFT OUTER JOIN(
				SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
					ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
					FROM EmploymentEnd)enddate 
				ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
		WHERE	
			HSM.HiringStatusID = 2
			AND EPSM.EmploymentProjectStatusMasterID=1
			AND SS.ActionID =  7 								
			AND Ms.ActionTaken = 7
			AND cm.ClientID<>110
			AND cm.ClientAccountTypeID=1		
			AND isnull(vm.VisaID,0)<>13
			AND VisaExpiryDate<=dateadd(month,1, GETDATE())
		ORDER BY E.EmploymentStartDate

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

