


CREATE PROCEDURE [Usp_ML_Hotlist_Candidate]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 06/11/2019
	-- Description	: Get the list of hotlist candidate contract completed within 45 days before
	--Parameters	: Exec [Usp_ML_Hotlist_Candidate] 1 				   
	-- =============================================				
@CompanyID TINYINT=1
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;
	   	 
				 SELECT CandidateID 
				 INTO #tmpcand FROM (
					SELECT CM.CandidateID		 		
						FROM Selection S WITH(NOLOCK)
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
						INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
						INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID
						INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
						LEFT OUTER JOIN RequirementVMSManager RVM  WITH(NOLOCK)		on RVM.RequirementID=RM.RequirementID
						LEFT OUTER JOIN ClientContactTxn CCT  WITH(NOLOCK)	on CCT.ClientContactTxnID=RVM.ClientContactTxnID
						LEFT OUTER JOIN RequirementUserTxn RUT  WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
						LEFT OUTER JOIN UserMaster ACname  WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
						LEFT OUTER JOIN UserMaster TLname  WITH(NOLOCK)		on TLname.UserID=RUT.TeamLead
						INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
						INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
						INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
						LEFT JOIN CandidateContactTxn CACT WITH(NOLOCK) ON CACT.CandidateID = CM.CandidateID
						LEFT JOIN Beta_vw_AddressDetail VV ON VV.AddressID = CACT.AddressID
						INNER JOIN EmploymentProjectStatusDetail  EWCL 
							WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
						INNER JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON 
						 EPSM.EmploymentProjectStatusMasterID=EWCL.EmploymentProjectStatusMasterID 
						LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
							RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
							FROM EmploymentEnd 	
							) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
					WHERE S.CompanyID=1 AND EWCL.EmploymentProjectStatusMasterID in (1,10,11)
						AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
						AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),45)
						AND NOT EXISTS(SELECT 1 FROM ResumeMatch  WITH(NOLOCK) WHERE ResumeMatch.CandidateID  = s.CandidateID AND Source = 'C' AND CAST(CreatedDate AS DATE) = CAST(GETDATE() AS DATE) )
				union
				SELECT CandidateID FROM CandidateFlag  S WITH(NOLOCK)
				WHERE FlagID=27					
				AND NOT EXISTS(SELECT 1 FROM ResumeMatch  WITH(NOLOCK) WHERE ResumeMatch.CandidateID  = s.CandidateID AND 
					Source = 'C' AND CAST(CreatedDate AS DATE) = CAST(GETDATE() AS DATE))
				)cand					
			 
			 DECLARE @cnt INT=0
			 SELECT @cnt=COUNT(0) FROM #tmpcand
			 
			 IF(@cnt>0)
				BEGIN
			 		SELECT CandidateID FROM #tmpcand
					
				END
			 ELSE
				 BEGIN
					Select null as CandidateID
				 END
			DROP TABLE #tmpcand
	   END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

