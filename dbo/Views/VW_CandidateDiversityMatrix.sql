CREATE VIEW [dbo].[VW_CandidateDiversityMatrix]
/*
----	Author	 : Sandip Patel
----	Created On : 01-15-2023
----	Decription : Candidate Diversity summary
----	Change History : 
----	Srno	Updated By		Updated On		DESC
		1		Sandip			2023Jun28		Add Client and Vetaran fields for Candidate Diversity report. And data filtered by 2015
*/
AS
SELECT DISTINCT S.CandidateID, CONCAT(CM.FirstName,' ', CM.LastName) DisplayName, CM.Email,  E.EmploymentStartDate, RM.IsRAR ,ISNULL(GM.GenderText,'None-mentioned') AS Gender, 
CASE WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) = 0 THEN '1. 0 Exp'
     WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) BETWEEN 1 and 3  THEN '2. 1->3 Exp'
     WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) BETWEEN 4 and 5  THEN '3. 3-> 5 Exp'
     WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) BETWEEN 6 and 10  THEN '4. 5->10 Exp'
     WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) BETWEEN 11 and 20  THEN '5. 11->20 Exp'
     WHEN ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) BETWEEN 21 and 30  THEN '6. 21->30 Exp'
	ELSE '7. MoreThan31'
	    END Experience
, CASE WHEN UM.UserID in (435,8) then 'Geet_AM' ELSE UM.DisplayUserName END AS AccountManager--, UMSDM.DisplayUserName AS SDM
--,ISNULL((DATEDIFF(MONTH, cpe.StartDate, cpe.EndDate)/12),0) as PastExp
, HRM.HumanRaceText
, UME.DisplayUserName
,CL.ClientName as Client
,Veteran = CASE WHEN EXISTS(Select 1 from CandidateFlag cf WITH(NOLOCK) WHERE FlagID = 19 and cf.CandidateID = s.CandidateID ) THEN 1 ELSE 0 END
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EPS.EmploymentOATXNID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)	ON S.RequirementID=RM.RequirementID
			INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID=CL.ClientID
			LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID	
			LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID	
			--LEFT JOIN CandidateResume cr WITH(NOLOCK) ON cr.CandidateID=CM.CandidateID
			--LEFT JOIN ResumeExperiences rs WITH(NOLOCK) ON cr.ResumeID=rs.ResumeID
			--LEFT JOIN ExperienceDetail ed WITH(NOLOCK) ON rs.ExperiencesID=ed.ExperiencesID
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
			LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RUT.AccountManager
			LEFT JOIN UserMaster UME WITH(NOLOCK) ON UME.UserID = E.CreatedBy
			 
			LEFT JOIN 
			(
			Select CandidateID ,  MIN(StartDate) as StartDate, MAX(EndDate) as EndDate
			 FROM  CandidatePastEmployment cpe WITH(NOLOCK) 
				Group by CandidateID 
			  
			 ) cpe on cpe.CandidateID = CM.CandidateID
			
			WHERE S.CompanyID=1 
				   AND MS.ActionTaken=7 
				    AND  CL.ClientID <> 110 
				   AND (HSM.HiringStatusID  = 2
								OR EmploymentProjectStatusMasterID in (4,5,7,8))

				    AND EmploymentStartDate IS NOT NULL
					AND CAST(MS.ActionTakenDate as DATE) >= CAST('2015-01-01 00:00:00.000' as date)
				--    AND HRM.HumanRaceID = 7
	 --AND UM.DisplayUserName Like '%Geet%'			   
		  --Order by E.EmploymentStartDate 
------ 3121

GO

