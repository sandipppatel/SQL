
CREATE PROCEDURE [Beta_usp_Report_OnBoarding_Checklist_Status]
/*
Author: Haresh Kyada
Created On :06-29-2021
DECLARE 
*/
@CompanyID TINYINT=0
,@OfferAcceptedID INT=0
,@CandidateID INT=0
 AS
BEGIN
	BEGIN TRY		
		
			--DECLARE @cols AS NVARCHAR(MAX),
		--   @query  AS NVARCHAR(MAX);

		
		

		SELECT 
			COUNT(1) OVER() AS TotalCount
			,RM.RequirementID
			,S.CandidateID
			,S.SelectionID
			,isnull(cand.FirstName, '')+' '+isnull(cand.LastName, '') AS CandidateName
			,RM.RequirementCode
			,DM.DepartmentName
			,RAD.BaseAddress
			,CLM.ClientName
			,CONVERT(VARCHAR(12),MS.ActionTakenDate,101) as ActionTakenDate
			,OAM.OfferAcceptedID			
			,OBCM.OnboardingCheckListName
            ,OCM.ClientID 
			,CONVERT(VARCHAR(12),OCD.StartDate,101) as StartDate
			,CONVERT(VARCHAR(12),OCD.EndDate,101) as EndDate            
			,OnboardingChecklistStatus=CASE WHEN OCD.StartDate IS NULL AND OCD.EndDate IS NULL THEN 'Not started'
					WHEN OCD.StartDate IS NOT NULL AND OCD.EndDate IS NULL THEN 'In Process'
					WHEN OCD.StartDate IS NOT NULL AND OCD.EndDate IS NOT NULL THEN 'Completed'
				END			
			,OCM.DepartmentID
			,OCM.ZipCodeID
			,OCM.OnboardingCheckListClientMappingTxnID
			,OCD.OfferAcceptedChecklistDateTxnID	
			,OCD.OnboardingCheckListMasterID
								
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN CandidateMaster cand WITH(NOLOCK)
				ON cand.CandidateID=S.CandidateID

			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			INNER JOIN RequirementLocation RL WITH(NOLOCK)
				ON RL.RequirementID=RM.RequirementID
			INNER JOIN DepartmentMaster DM WITH(NOLOCK)
				ON DM.DepartmentID=RM.DepartmentID
			INNER JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)

				ON RAD.AddressID=RL.AddressID
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) 
				ON oTxn.MultipleSelectionID= MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
				ON OAM.OfferAcceptedID= oTxn.OfferAcceptedID
			INNER JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID= RM.ClientID
			INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) 
				ON OCD.OfferAcceptedID= OAM.OfferAcceptedID
			INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) 				
				ON OCM.ClientID=CLM.ClientID
					AND OCM.DepartmentID=RM.DepartmentID 
					AND OCM.ZipCodeID=RAD.ZIPCodeID
					AND OCM.OnboardingCheckListMasterID=OCD.OnboardingCheckListMasterID
			INNER JOIN OnboardingCheckListMaster OBCM WITH(NOLOCK)
				ON OBCM.OnboardingCheckListMasterID=OCM.OnboardingCheckListMasterID
			WHERE S.CompanyID=@CompanyID
				AND ms.ActionTaken=7 
				AND ss.actionID=7
				AND ((@OfferAcceptedID>0 AND  OAM.OfferAcceptedID=@OfferAcceptedID) OR (@OfferAcceptedID=0 AND 1=1))
				AND ((@CandidateID>0 AND  S.CandidateID=@CandidateID) OR (@CandidateID=0 AND 1=1))
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

