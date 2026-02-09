


CREATE PROCEDURE [Usp_ML_Hotlist_CandidateDetail]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 13/11/2019
	-- Description	: Get the list of hotlist candidate contract completed within 45 days before
	--Parameters	: Exec [dbo].[Usp_ML_Hotlist_CandidateDetail]  @CandidateID = 1242510
	-- =============================================				
@CandidateID INT=0
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

	   IF EXISTS(  SELECT  1 FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
			
			LEFT JOIN CandidateContactTxn CACT WITH(NOLOCK) ON CACT.CandidateID = CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail VV ON VV.AddressID = CACT.AddressID

			INNER JOIN EmploymentProjectStatusDetail  EWCL 
				    WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
			--LEFT OUTER JOIN (
			--		SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
			--		RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
			--		FROM EmploymentEnd 	
			--		) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
		WHERE S.CompanyID=1 AND EWCL.EmploymentProjectStatusMasterID in (1,10,11)
			--AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
			--AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),45)
			AND S.CandidateID = @CandidateID)
	   BEGIN

	   SELECT top 1
		RM.RequirementID
		,CM.CandidateID
		,vv.ZIPCode
		,JTM.JobTitleText
		,[CandidateResume] = (SELECT TOP 1 cr.ResumeContent from CandidateResume cr WITH(NOLOCK) Where cr.CandidateID = @CandidateID)
		,CandidateSkill = CONCAT((SELECT STUFF((SELECT ',' + sm.SkillName from CandidateResume SR WITH(NOLOCK)
					   Inner join ResumeSkills RSs WITH(NOLOCK) ON RSs.ResumeID = SR.ResumeID
					   Inner join SkillDetail SD WITH(NOLOCK) ON sd.SkillsID = RSs.SkillsID
					   Inner join SkillMaster SM WITH(NOLOCK) ON SM.SkillID = SD.SkillID
					    Where sr.CandidateID = @CandidateID FOR XML PATH('')),1,1,'')),
					    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE((Select top 1 RSS.SearchString from RequirementSearchString RSS WITH(NOLOCK) Where RSS.RequirementID = RM.RequirementID ),' OR ',', '),' AND ',', '),' NOR ',',')
						  ,')',''),'(',''),'"','')) 
		FROM Selection S WITH(NOLOCK)
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
			
			LEFT JOIN CandidateContactTxn CACT WITH(NOLOCK) ON CACT.CandidateID = CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail VV ON VV.AddressID = CACT.AddressID

			INNER JOIN EmploymentProjectStatusDetail  EWCL 
				    WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
			--LEFT OUTER JOIN (
			--		SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
			--		RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
			--		FROM EmploymentEnd 	
			--		) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
		WHERE S.CompanyID=1 AND EWCL.EmploymentProjectStatusMasterID in (1,10,11)
			--AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
			--AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),45)
			AND S.CandidateID = @CandidateID
			--ORDER BY CAST(a.EmploymentExpectedEndDate as DATE)
		  END
		  ELSE
		  BEGIN
			   SELECT 
		0 as RequirementID
		,0 as CandidateID
		,ZIPCode = null
		,JobTitleText = null
		,[CandidateResume] = null
		,CandidateSkill = null
 
		  END

	   END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

