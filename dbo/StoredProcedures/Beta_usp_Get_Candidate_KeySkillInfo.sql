CREATE PROCEDURE [Beta_usp_Get_Candidate_KeySkillInfo] 
--===============================================
	--Author		: SHAILESH DESAI
	--Created ON.	: 02/March/2023
	--Description :	Candidate Key Skill Template Info for individual candidate
	--Parameter	:	exec [Beta_usp_Get_Candidate_KeySkillInfo] 1250876   
--===============================================
--Change History
--Sr,No         Name                   Date              CAB ID/Reason															Changes 
-- 1.		Anugrah Shrivastava	     14 August 2023		Want to fetch skills from the original skilldetail table	    Updated the select query to use SKillDetail table instead of CandidateSkillMaster
-- 2.           Sunil Jadhav          18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team 
-- 3.           Kruti Tur            08-Feb-2024        Added keyskill join to get data - 10096
-- =============================================
 @CandidateID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	IF(EXISTS(SELECT 1 FROM [dbo].KeySkills WITH(NOLOCK) WHERE CandidateID = @CandidateID) )
	BEGIN 
	SELECT 
	s.CandidateID		
		,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
		, ISNULL(Club,JobTitleText) AS ClubName
		,Payrate
		,CurrentLocation
		,LastAssignment 
		,TentativeEndofAssignmentDate as TentativeEndofAssignment
		,WorkAuthorizationStatus
		
		,WorkhistorywithRangam
		,OverallYearsofExperience
		,CompensationRange
		,SkillsSummary
		,TravelPreference
		,TargetedRole
		,CurrentJobSearchStatus	
	 FROM KeySkills s 
	 INNER JOIN Beta_vw_Candidate_All_Detail CM on CM.CandidateID = s.CandidateID
	  where s.CandidateID = @CandidateID
	END 
	ELSE 
	BEGIN 
	SELECT CM.CandidateID		
		,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
		,JobTitleText AS ClubName
		,CONCAT(CMM.CurrencySymbol,CAST(MinSalary AS Varchar(50))) + '-' + CONCAT(CMM.CurrencySymbol,CAST(MaxSalary AS Varchar(50))) +'/'+ CM.PayRateTypeText AS Payrate
		,cm.MainAddress AS CurrentLocation
		--,LastAssignment = (SELECT Top 1 JobTitle +' , ' + EmployerName FROM [dbo].[CandidatePastEmployment] WITH(NOLOCK) WHERE CandidateID = @CandidateID ORDER BY 1 DESC)
		--,TentativeEndofAssignment = (SELECT Top 1 EndDate FROM [dbo].[CandidatePastEmployment] WITH(NOLOCK) WHERE CandidateID = @CandidateID ORDER BY 1 DESC)
		,LastAssignment = CASE WHEN hired.CandidateID > 0 THEN	
								(SELECT Top 1  JTM.JobTitleText +' , '+ clm.ClientName
								FROM Selection S WITH (NOLOCK)		
								INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
								INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
								INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
								INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID		
								INNER JOIN ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID
								LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
								WHERE SS.ActionID = 7			
									AND MS.ActionTaken = 7
									AND OAM.HiringStatusID=2
									AND EOTxn.EmploymentOATXNID IS NOT NULL
									AND SS.CompanyID=1
									AND S.CandidateID = @CandidateID)
							WHEN pasthired.CandidateID > 0 THEN
								(SELECT TOP 1 JTM.JobTitleText +' , '+ lst.ClientName FROM Beta_Vw_TotalHiredCandidateList lst
									LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = lst.RequirementID
									LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
									WHERE lst.CandidateID = @CandidateID)
							ELSE
								(SELECT Top 1 JobTitle +' , ' + EmployerName FROM [dbo].[CandidatePastEmployment] WITH(NOLOCK) 
								WHERE CandidateID = @CandidateID ORDER BY 1 DESC)
						  END
		,TentativeEndofAssignment = 		
									CASE WHEN hired.CandidateID > 0 THEN	
											(SELECT Top 1 OAM.OfferAcceptedEndDate
											FROM Selection S WITH (NOLOCK)		
											INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
											INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
											INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
											INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
											LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID		
											INNER JOIN ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID
											WHERE SS.ActionID = 7			
												AND MS.ActionTaken = 7
												AND OAM.HiringStatusID=2
												AND EOTxn.EmploymentOATXNID IS NOT NULL
												AND SS.CompanyID=1
												AND S.CandidateID = @CandidateID)
										WHEN pasthired.CandidateID > 0 THEN
											(SELECT TOP 1 EmploymentEndDate FROM Beta_Vw_TotalHiredCandidateList lst
												LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = lst.RequirementID
												LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
												WHERE lst.CandidateID = @CandidateID)
										ELSE
											(SELECT Top 1 EndDate FROM [dbo].[CandidatePastEmployment] WITH(NOLOCK) 
											WHERE CandidateID = @CandidateID ORDER BY 1 DESC)
										END
		,cm.VisaName AS WorkAuthorizationStatus
		--,WorkhistorywithRangam = ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar),0) +' Y '+ ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())%12) AS VARCHAR),0) + ' M'
		,WorkhistorywithRangam = (SELECT TOP 1 ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar),0) +' Y '+ ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())%12) AS VARCHAR),0) + ' M' FROM Selection S WITH(NOLOCK) --ON CM.CandidateID=s.CandidateID				
			LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN Employment E WITH(NOLOCK) ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
			WHERE MS.ActionTaken = 7 AND S.CandidateID = @CandidateID
			)
		,CAST(TotalYears AS Varchar(10)) + ' years' AS OverallYearsofExperience
		,CONCAT(CMM.CurrencySymbol,CAST(MinSalary AS Varchar(50))) + '-' + CONCAT(CMM.CurrencySymbol,CAST(MaxSalary AS Varchar(50))) +'/'+ CM.PayRateTypeText AS CompensationRange
		,SkillsSummary = STUFF((SELECT ', ' + sm.SkillName
					FROM SkillDetail sd WITH (NOLOCK)
					INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID=SDPL.SkillDetailID
							LEFT JOIN SkillLevelMaster slm WITH (NOLOCK)
								ON slm.SkillLevelID=sd.SkillLevelID	
							INNER JOIN SkillMaster sm WITH (NOLOCK)
								ON sm.SkillID=sd.SkillID
							INNER JOIN ResumeSkills rs  WITH (NOLOCK)
								ON RS.SkillsID=sd.SkillsID
							INNER JOIN CandidateResume cr WITH (NOLOCK)
								ON cr.ResumeID=RS.ResumeID
						WHERE CR.CandidateID=@CandidateID AND rs.CompanyID=1
						ORDER BY SDPL.PriorityLevel DESC						
					FOR XML path('')
					), 1, 1, '')
		,TM.WillingToTravelText AS TravelPreference
		,CM.JobTitleText AS TargetedRole
		,CA.AvailableWithIn AS CurrentJobSearchStatus		
	FROM Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)			
			LEFT JOIN Beta_vw_HiredCandidateList hired ON hired.CandidateID=CM.CandidateID
			LEFT JOIN CurrencyMaster CMM WITH(NOLOCK) ON CMM.CountryID = CM.CountryID
			LEFT JOIN CandidateTravel CT WITH(NOLOCK) ON CT.CandidateID = CM.CandidateID
			LEFT JOIN TravelMaster TM WITH(NOLOCK) ON TM.TravelID = CT.TravelID
			LEFT JOIN CandidateAvailability CA WITH(NOLOCK) ON CA.CandidateID = CM.CandidateID	
			LEFT JOIN Beta_Vw_TotalHiredCandidateList pasthired ON pasthired.CandidateID=CM.CandidateID
	WHERE CM.CandidateID=@CandidateID 

	END 
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

