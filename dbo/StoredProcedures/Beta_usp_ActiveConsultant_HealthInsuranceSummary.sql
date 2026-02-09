CREATE PROCEDURE  [Beta_usp_ActiveConsultant_HealthInsuranceSummary] 
/*
	Author		:	Haresh Kyada and Vishmay and Sandip 
	Update date	:	25-Aug-2020
	Description	:	Get Health Insurance Report details ................... 				
	Parameters	:	Exec [Beta_usp_ActiveConsultant_HealthInsuranceSummary] 
*/
--Declare
AS       
BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

SELECT  

			--ROW_NUMBER() OVER (ORDER BY Ss.SelectionID ASC) AS 'Rownum'
			CM.CandidateID
			,CandidateName=ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),cm.Email)
			,CONVERT(VARCHAR(15),CM.Birthdate,101) AS DOB
			,vCM.ZipCode AS CandidateZipcode
			,GM.GenderText AS Gender
			,DOH = CONVERT(VARCHAR(15),MS.ActionTakenDate,101)
			,CLI.ClientName
			--,RM.RequirementID
			,RM.RequirementCode
			,ISNULL(AD.Zipcode,'Remote') AS RequirementZipcode 
			,EmploymentStartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)
			,EmploymentEndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)
			,HIM.HealthInsuranceName		
			,CASE WHEN EHI.IsInsured = 1 THEN 'Yes' ELSE 'No' END AS [Is Insured]
			,EHIC.Comments AS Notes
			,InsuranceStartDate = CONVERT(VARCHAR(15),EHI.StartDate,101)
			,InsuranceEndDate = CONVERT(VARCHAR(15),EHI.EndDate,101)		
			,HICT.TypeOfCoverage
			,EHIM.MembershipID
			,COST.[CostToCompany]
			,COST.[OutOfPocket]
			,COST.[CostToCompanyRateTypeID]
			,COST.[OutOfPocketRateTypeID]
			,COUNT(1) over() as TotalCount
		FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
				
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
				ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
					AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID
			INNER JOIN SingleSelection S WITH(NOLOCK)
				ON S.SelectionID=MS.SelectionID
			INNER JOIN [dbo].[vw_CandidateBasicDetail] vCM WITH(NOLOCK)
				ON vCM.CandidateID=SS.CandidateID
			INNER JOIN [dbo].[CandidateMaster] CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
				LEFT JOIN RequirementLocation RL WITH(NOLOCK)
				ON RM.RequirementID=RL.RequirementID
				LEFT JOIN [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK)
				ON Ad.AddressID = RL.AddressID
			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID

			INNER JOIN Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			 LEFT JOIN GENDERMaster GM WITH(NOLOCK)
				    ON GM.GenderID = E.GenderID
		-------------Employment Health Insurance JOIN-------------------
			LEFT JOIN EmploymentHealthInsurance EHI WITH (NOLOCK)
			ON E.EmploymentOATXNID = EHI.EmploymentOATXNID

			LEFT JOIN HealthInsuranceMaster HIM WITH (NOLOCK) 
			ON HIM.HealthInsuranceID = EHI.HealthInsuranceID

			LEFT JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK)
			ON HICT.HealthInsuranceCoverageTypeID = EHI.HealthInsuranceCoverageTypeID

			LEFT JOIN EmploymentHealthInsuranceMembership EHIM WITH(NOLOCK)
			ON EHIM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID

			LEFT JOIN EmploymentHealthInsuranceComment EHIC WITH(NOLOCK)
			ON EHIC.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID

			LEFT JOIN EmploymentHealthInsuranceCost as COST WITH(NOLOCK) 
			ON cost.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
		------------------------------------------------------------------
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
							RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
							FROM EmploymentEnd
						) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1					
		WHERE EPSD.EmploymentProjectStatusMasterID  IN (1,10,11)
				AND S.ActionID = 7
				AND Ms.actionTaken = 7
				AND OAM.HiringStatusID = 2
				
				AND RM.ClientID <> 110
				AND S.CompanyID=1
				AND ClientAccountTypeID = 1
						 
						 
		Order by CAST(E.EmploymentStartDate AS DATE) DESC, CM.CandidateID
		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

