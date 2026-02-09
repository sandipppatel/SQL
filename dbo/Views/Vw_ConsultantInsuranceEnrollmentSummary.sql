
CREATE VIEW [dbo].[Vw_ConsultantInsuranceEnrollmentSummary]
as
WITH Hired as(

SELECT S.SelectionId, S.CandidateID,
ISNULL(EmploymentStartDate, OAM.OfferAcceptedStartDate) HiredDate 
,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
,CM.Email, CM.Mobile, CASE WHEN RM.ClientID = 110 then 'In-House Employees' ELSE 'External Consultant' END [ConsultantType],
GenderID, HumanRaceID
FROM Selection S WITH(NOLOCK) 
INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID
INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
INNER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID			
LEFT OUTER JOIN (
						SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
						FROM EmploymentEnd ED WITH(NOLOCK) 
						WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
								WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
								GROUP BY ED1.EmploymentOATXNID)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
INNER JOIN Employment E WITH (NOLOCK) on EOTxn.EmploymentOATXNID = E.EmploymentOATXNID	
LEFT JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = s.CandidateID 
WHERE Ms.Actiontaken  = 7 AND  OAM.HiringStatusID = 2
AND Year(ISNULL(EmploymentStartDate, OAM.OfferAcceptedStartDate)) >= 2021 and CAST(enddate.EEDate as date)  >= CAST('2021-11-01' as date) 


)
Select DISTINCT hr.[ConsultantType]
	,CandidateName
	,Email
	,Mobile
	,HR.HiredDate	
	,CPT.YEAR as EnrollmentYear
	,CASE WHEN CPT.IsEnrollorDecline = 0 THEN 'Declined' WHEN (CPT.SelectionID is null) THEN 'Pending'
			WHEN  CPT.IsEnrollorDecline = 1 THEN 'Submitted'  END AS ActionStatus
	,InsuranceName as [Group]
	,CPT.CreatedDate AS ActionTakenDate
	,HIM.HealthInsuranceName
	,HR.CandidateID, GenderID, HumanRaceID
 from Hired HR 
Left join CandidatePlanTxn CPT WITH(NOLOCK) ON HR.SelectionID = CPT.SelectionID
--AND --CPT.CreatedDate between '2021-01-01' and '2021-11-26' and 
--CPT.YEAR >= 2021
LEFT JOIN CandidatePlanActive CPA WITH(NOLOCK) ON CPA.CandidatePlanTxnID=CPT.CandidatePlanTxnID		
LEFT JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
LEFT JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
LEFT JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID

GO

