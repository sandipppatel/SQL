CREATE PROCEDURE [Usp_Service_InsuranceEligibility_Before95Days] 
/*
	Author		:	Nehal Thakkar
	Update date	:	21-03-2016
	Description	:	Get HIRED Candidate (includes only Hired status not any other status like terminated or project completed) list details.
					Service will run Daily 11:00 AM EST					
					1st NOV - Exclude Talon and Viaquest candidate from the notification
 	Parameters	:	Exec [Usp_Service_InsuranceEligibility_Before95Days]   	
*/
--Declare
	 
AS       
BEGIN          	
	BEGIN TRY			
		SET NOCOUNT ON
		
		--Declare @StartDate DATETIME = GetDate()- 90 --102 start date set as 90 days before current date
		--		,@EndDate DATETIME = GetDATE() - 83 -- 95 end date set as week after 90 days
		
		SELECT 
			CC.CandidateID,
			ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,	
			CM.ClientName,	
			RM.RequirementID,		
			RM.RequirementCode,					
			E.EmploymentStartDate,
			a.EmploymentExpectedEndDate as EmploymentEndDate,						
			Enrolled = CASE WHEN EHI.IsInsured = 1 THEN 'Yes' ELSE 'No' END,
			EHIM.MembershipID,
			HICT.TypeOfCoverage
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)							ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)				ON RM.RequirementID=S.RequirementID							
			INNER JOIN ClientMaster CM WITH(NOLOCK)						ON CM.ClientID=RM.ClientID										
			INNER JOIN CandidateMaster CC WITH(NOLOCK)					ON CC.CandidateID=S.CandidateID
			left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CC.CandidateID
			INNER JOIN SingleSelection SS WITH(NOLOCK)					ON SS.SelectionID=S.SelectionID			
			INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)	ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN Employment E WITH (NOLOCK)					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
			-------------Employment Health Insurance JOIN-------------------
			LEFT JOIN EmploymentHealthInsurance EHI WITH (NOLOCK)		ON E.EmploymentOATXNID = EHI.EmploymentOATXNID
			INNER JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK)	ON HICT.HealthInsuranceCoverageTypeID = EHI.HealthInsuranceCoverageTypeID
			LEFT JOIN EmploymentHealthInsuranceMembership EHIM WITH(NOLOCK)	 ON EHIM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
			----------------------------------------------------------------
			LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID							
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
		WHERE 
			--(CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
			--		BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
			--			AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)	

			(DATEDIFF(Day, E.EmploymentStartDate, GetDate())=60 --We have to change this service effective 1/1/2018 and the reminder should come on 50th day from start date 
				AND 
				OAM.HiringStatusID = 2 AND EPSM.EmploymentProjectStatusMasterID = 1)

				AND SS.ActionID =  7 								
				AND Ms.ActionTaken = 7
				AND CM.ClientID<>110
				AND CM.ClientAccountTypeID = 1 ------  ONLY FOR RCI CA
				--AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
		ORDER BY E.EmploymentStartDate

		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

