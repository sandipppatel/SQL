

CREATE PROCEDURE [Beta_usp_Hotlist_Candidate]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 30/07/2019
	-- Description	: Get the list of hotlist candidate contract completed within 45 days before
	--Parameters	: Exec [Beta_usp_Hotlist_Candidate] '2019-04-01','2019-04-29',1,1 				   
	-- =============================================		
	
	/* 
		Updated By : Shailesh Desai
	    Woking for Redeployment Changes CAB ID 8717			
	 */

--SrNo. UpdatedDate           UpdatedBy            Description
--1.	12-FEB-2024		      Shailesh Desai	   CAB ID 10197

--DECLARE
 @CompanyID TINYINT=NULL--14
,@IsPastContractCompleted BIT = NULL--1  -- 1 = Filter Consultant That is Concluded , Terminated , Not Hired, Past Employee
,@StartDate VARCHAR(20)=NULL--  N'2020-01-01'
,@EndDate VARCHAR(20)=NULL--  N'2024-12-31'
,@ConnectedFilter INT=NULL-- 0

/*
	If Past Contract checkbox checked and Date not passed we set 60 days data
*/
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

	    IF(@IsPastContractCompleted > 0 AND (@StartDate IS NULL OR @StartDate = ''))
		BEGIN
			SET @StartDate = DATEADD(wk,DATEDIFF(wk,0,GETDATE()),-90)
			SET @EndDate = DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
		END		

	  ;WITH CTE AS ( SELECT ROW_NUMBER() OVER (
			ORDER BY S.SelectionID ASC
		) AS 'Rownum'
		,ROW_NUMBER() OVER (PARTITION By RM.RequirementID ORDER BY RM.RequirementID )RN
		,RM.RequirementID
		,CM.CandidateID
		,CM.FirstName
		,CM.LastName
		,CM.Email
		,RM.RequirementCode
		,CLM.ClientName
		,JTM.JobTitleText
		,ISNULL(CCT.ClientContactName,'--') as ClientContactName
		,ISNULL(ACname.DisplayUserName,'--') as AccountManager
		,ISNULL(TLname.DisplayUserName,'--') as TeamLead
		,ISNULL(SDMname.DisplayUserName,'--') as ServiceDeliveryManager		
		,EPSM.EmploymentProjectStatusText as EmploymentProjectStatus
		,CONVERT(VARCHAR(10),Emp.EmploymentStartDate ,101)as EmploymentStartDate
		,ISNULL(CONVERT(VARCHAR(10),a.EmploymentExpectedEndDate,101),'--') as EmploymentExpectedEndDate
		,Concat(VV.CityName, ', ',VV.StateName) AS ConsultantAddress,
		HiringManager=chms.ClientHiringManagerName
		,HiringManagerEmail=chms.Email
		,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')
		,cFlags.IsTalentShowcase	
		,JTM.JobTitleText AS CandidateJobtitle	
		,DATEDIFF(day, GETDATE() , a.EmploymentExpectedEndDate) Employmentexpiredays
		,OAM.PayRateToCandidate
		,ISNULL(RCUser.DisplayUserName,CHUser.DisplayUserName) as OnBoardingExecutive
		,ISNULL(Cur.CurrencySymbol,'$') + CAST(OAM.PayRateToCandidate AS Nvarchar(50)) AS CurrencySymbol
		,OAM.OfferAcceptedID
		,RCT.ConnectedStatusID
		,EWCL.ProjectStatusComment
		,Emp.IsExtensionReceived
		FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			LEFT JOIN Beta_vw_Candidate_Flags cFlags WITH(NOLOCK) ON cFlags.CandidateID = S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
			INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			LEFT OUTER JOIN RequirementVMSManager RVM  WITH(NOLOCK)		on RVM.RequirementID=RM.RequirementID
			LEFT OUTER JOIN ClientContactTxn CCT  WITH(NOLOCK)	on CCT.ClientContactTxnID=RVM.ClientContactTxnID
			LEFT OUTER JOIN RequirementUserTxn RUT  WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster ACname  WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
			LEFT OUTER JOIN UserMaster TLname  WITH(NOLOCK)		on TLname.UserID=RUT.TeamLead
			LEFT OUTER JOIN UserMaster SDMname  WITH(NOLOCK)		on SDMname.UserID=RUT.SDMID
			INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
			INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
			LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
			/* start - Added by Nipul on 06/24/2019 to add candidate location */
			LEFT JOIN CandidateContactTxn CACT WITH(NOLOCK) ON CACT.CandidateID = CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail VV ON VV.AddressID = CACT.AddressID
			/* end - Added by Nipul on 06/24/2019 to add candidate location */

			INNER JOIN EmploymentProjectStatusDetail  EWCL 
				WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
			INNER JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON 
				 EPSM.EmploymentProjectStatusMasterID=EWCL.EmploymentProjectStatusMasterID 
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 	
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1			
			LEFT OUTER JOIN(SELECT top 1 CandidateID,JobTitle
					FROM CandidatePastEmployment Order by EndDate desc) b ON b.CandidateID = CM.CandidateID
			--LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID
			
			LEFT JOIN (SELECT MAX(RCTeamMemberID) as RCTeamMemberID,EmploymentOATXNID FROM RCCaseMaster WITH(NOLOCK)
				GROUP BY EmploymentOATXNID
				)RCMember ON RCMember.EmploymentOATXNID=Etxn.EmploymentOATXNID
			--LEFT JOIN  RCCaseMaster RCMember WITH(NOLOCK) ON  RCMember.EmploymentOATXNID = Etxn.EmploymentOATXNID			
			LEFT JOIN  UserMaster RCUser WITH(NOLOCK) ON  RCUser.UserID=RCMember.RCTeamMemberID
			Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
			LEFT JOIN  UserMaster CHUser WITH(NOLOCK) ON  CHUser.UserID=CH.RangamCareID
			LEFT OUTER JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID
			LEFT JOIN  RedeploymentConnectedStatusTxn RCT WITH(NOLOCK) ON  RCT.OfferAcceptedID = OAM.OfferAcceptedID			
		WHERE S.CompanyID=@CompanyID 
			--AND EWCL.EmploymentProjectStatusMasterID in (1,10,11)   --Condition Comment by Shailesh Desai ON 23 JAN 2023

			----Condition Added by Shailesh Desai ON 23 JAN 2023
			AND ((@IsPastContractCompleted=0 AND (EWCL.EmploymentProjectStatusMasterID IN (1,10,11)
			AND (@StartDate IS NOT NULL AND CAST(a.EmploymentExpectedEndDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			OR (@StartDate IS NULL AND (a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0) 
			AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),61)))))
			) OR (@IsPastContractCompleted = 1 AND (EWCL.EmploymentProjectStatusMasterID NOT IN (1,10,11)
			AND (@StartDate IS NOT NULL AND CAST(a.EmploymentExpectedEndDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			OR (@StartDate IS NULL AND 1=1)))))
			AND ((@ConnectedFilter = 0 AND 1=1) OR (@ConnectedFilter > 0 AND RCT.ConnectedStatusID = @ConnectedFilter))

			------END Condition Added by Shailesh Desai ON 23 JAN 2023

			--AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
			--AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),60)
			AND RM.ClientID<>110			
			)
			SELECT Rownum
		,RequirementID
		,CandidateID
		,FirstName
		,LastName
		,Email
		,RequirementCode
		,ClientName
		,JobTitleText
		,ClientContactName
		,AccountManager
		,TeamLead
		,ServiceDeliveryManager		
		, EmploymentProjectStatus
		, EmploymentStartDate
		, EmploymentExpectedEndDate
		,ConsultantAddress,
		HiringManager
		,HiringManagerEmail
		,HiringManagerPhone
		,IsTalentShowcase	
		,CandidateJobtitle	
		, Employmentexpiredays
		,PayRateToCandidate
		,OnBoardingExecutive
		, CurrencySymbol
		,OfferAcceptedID
		,ConnectedStatusID
		,ProjectStatusComment
		,IsExtensionReceived 
		from CTE
		WHERE RN=1
		ORDER BY EmploymentExpectedEndDate
	   END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

